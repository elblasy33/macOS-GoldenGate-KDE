import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.taskmanager as TaskManager
import org.kde.pipewire as PipeWire

PlasmoidItem {
    id: root

    preferredRepresentation: fullRepresentation

    readonly property int baseIconSize: Plasmoid.configuration.iconSize || 44
    readonly property real maxZoom: Plasmoid.configuration.maxScale || 1.32
    readonly property real zoomRangeIcons: Plasmoid.configuration.zoomRange || 2.5
    readonly property int animMs: Plasmoid.configuration.animDuration || 120
    readonly property int baseSpacing: Plasmoid.configuration.iconSpacing !== undefined ? Plasmoid.configuration.iconSpacing : 8
    readonly property bool bounceEnabled: Plasmoid.configuration.enableBounce !== undefined ? Plasmoid.configuration.enableBounce : true
    readonly property bool thumbnailsEnabled: Plasmoid.configuration.showThumbnails !== undefined ? Plasmoid.configuration.showThumbnails : true

    // Panel edge the Dock sits on. Desktop/floating placement behaves like a bottom Dock.
    readonly property int dockEdge: {
        switch (Plasmoid.location) {
        case PlasmaCore.Types.TopEdge:
        case PlasmaCore.Types.LeftEdge:
        case PlasmaCore.Types.RightEdge:
            return Plasmoid.location
        default:
            return PlasmaCore.Types.BottomEdge
        }
    }
    readonly property bool vertical: dockEdge === PlasmaCore.Types.LeftEdge || dockEdge === PlasmaCore.Types.RightEdge

    // Continuous cursor tracking along the Dock (X on top/bottom panels, Y on left/right panels)
    property bool mouseInside: false
    property real dockMousePos: -1000
    readonly property real effectRadius: Math.max(70, (baseIconSize + baseSpacing) * zoomRangeIcons)

    TaskManager.TasksModel {
        id: tasksModel
        sortMode: TaskManager.TasksModel.SortManual
        groupMode: TaskManager.TasksModel.GroupApplications
        filterByVirtualDesktop: Plasmoid.configuration.showOnlyCurrentDesktop
        filterByActivity: false
        filterByScreen: false
        launchInPlace: true
        launcherList: Plasmoid.configuration.launchers
        onLauncherListChanged: {
            Plasmoid.configuration.launchers = launcherList
        }
    }

    fullRepresentation: Item {
        id: dockContainer
        // Stable length: never resizes the Wayland panel surface on hover (zero jitter!)
        Layout.minimumWidth: root.vertical ? 0 : taskRow.implicitWidth + 16
        Layout.preferredWidth: root.vertical ? -1 : taskRow.implicitWidth + 16
        Layout.minimumHeight: root.vertical ? taskRow.implicitHeight + 16 : 0
        Layout.preferredHeight: root.vertical ? taskRow.implicitHeight + 16 : -1
        Layout.fillWidth: root.vertical
        Layout.fillHeight: !root.vertical
        clip: false

        // Compute safe max scale that fits cleanly inside the panel thickness without clipping
        readonly property real thickness: root.vertical ? width : height
        readonly property real safeMaxScale: Math.min(
            root.maxZoom,
            Math.max(1.0, (thickness - 8) / Math.max(24, root.baseIconSize))
        )

        HoverHandler {
            id: rowHover
            onHoveredChanged: {
                root.mouseInside = hovered
                if (!hovered) root.dockMousePos = -1000
            }
            onPointChanged: {
                if (hovered) {
                    var pt = taskRow.mapFromItem(dockContainer, point.position.x, point.position.y)
                    root.dockMousePos = root.vertical ? pt.y : pt.x
                }
            }
        }

        // One row on top/bottom panels, one column on left/right panels
        Grid {
            id: taskRow
            anchors.centerIn: parent
            rows: root.vertical ? -1 : 1
            columns: root.vertical ? 1 : -1
            spacing: root.baseSpacing

            Repeater {
                id: taskRepeater
                model: tasksModel

                delegate: Item {
                    id: taskDelegate
                    required property int index
                    required property var model

                    // Fixed cell length along the Dock = ZERO relayout jitter on hover!
                    width: root.vertical ? dockContainer.width : root.baseIconSize + 4
                    height: root.vertical ? root.baseIconSize + 4 : dockContainer.height

                    // Smooth continuous cosine-squared bell curve based on exact pixel distance
                    readonly property real itemCenter: root.vertical ? y + height * 0.5 : x + width * 0.5
                    readonly property real normDist: root.mouseInside
                        ? Math.min(1.0, Math.abs(root.dockMousePos - itemCenter) / root.effectRadius)
                        : 1.0
                    readonly property real wave: root.mouseInside ? Math.cos(normDist * Math.PI * 0.5) : 0.0
                    readonly property real targetScale: dockContainer.safeMaxScale <= 1.01
                        ? 1.0
                        : 1.0 + (dockContainer.safeMaxScale - 1.0) * (wave * wave)

                    // GPU-accelerated scale (locked 60/120fps, silky smooth!)
                    property real iconScale: targetScale
                    Behavior on iconScale {
                        NumberAnimation {
                            duration: root.animMs
                            easing.type: Easing.OutCubic
                        }
                    }

                    // macOS launch bounce away from the screen edge (clamped cleanly inside panel thickness)
                    property real bounceOffset: 0
                    SequentialAnimation {
                        id: bounceAnim
                        NumberAnimation { target: taskDelegate; property: "bounceOffset"; to: -8; duration: 120; easing.type: Easing.OutQuad }
                        NumberAnimation { target: taskDelegate; property: "bounceOffset"; to: 0; duration: 150; easing.type: Easing.OutBounce }
                    }

                    Kirigami.Icon {
                        id: appIcon
                        width: root.baseIconSize
                        height: root.baseIconSize
                        // Sits next to the dot on the screen-edge side and grows away from it.
                        // Plain x/y instead of edge-conditional anchors: those don't reset when the panel moves.
                        readonly property real gap: 3 - taskDelegate.bounceOffset
                        x: root.dockEdge === PlasmaCore.Types.LeftEdge ? runningDot.x + runningDot.width + gap
                            : root.dockEdge === PlasmaCore.Types.RightEdge ? runningDot.x - width - gap
                            : Math.round((parent.width - width) / 2)
                        y: root.dockEdge === PlasmaCore.Types.TopEdge ? runningDot.y + runningDot.height + gap
                            : root.dockEdge === PlasmaCore.Types.BottomEdge ? runningDot.y - height - gap
                            : Math.round((parent.height - height) / 2)
                        transformOrigin: root.dockEdge === PlasmaCore.Types.TopEdge ? Item.Top
                            : root.dockEdge === PlasmaCore.Types.LeftEdge ? Item.Left
                            : root.dockEdge === PlasmaCore.Types.RightEdge ? Item.Right
                            : Item.Bottom
                        scale: taskDelegate.iconScale
                        z: taskDelegate.iconScale > 1.05 ? 2 : 1
                        source: model.decoration
                        smooth: true
                    }

                    // macOS running / active indicator dot, on the screen-edge side
                    Rectangle {
                        id: runningDot
                        // Length along the Dock: a wider pill while the app is active
                        property real dotLength: model.IsActive ? 10 : 4
                        x: root.dockEdge === PlasmaCore.Types.LeftEdge ? 2
                            : root.dockEdge === PlasmaCore.Types.RightEdge ? parent.width - width - 2
                            : Math.round((parent.width - width) / 2)
                        y: root.dockEdge === PlasmaCore.Types.TopEdge ? 2
                            : root.dockEdge === PlasmaCore.Types.BottomEdge ? parent.height - height - 2
                            : Math.round((parent.height - height) / 2)
                        width: root.vertical ? 4 : dotLength
                        height: root.vertical ? dotLength : 4
                        radius: 2
                        visible: !model.IsLauncher
                        color: model.IsActive ? "#FFFFFF" : "#A6FFFFFF"
                        Behavior on dotLength {
                            NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                        }
                    }

                    // Right-click macOS context menu
                    QQC2.Menu {
                        id: ctxMenu
                        QQC2.MenuItem {
                            text: "New Window"
                            icon.name: "window-new"
                            onTriggered: tasksModel.requestNewInstance(tasksModel.makeModelIndex(taskDelegate.index))
                        }
                        QQC2.MenuItem {
                            text: model.IsMinimized ? "Restore Window" : "Minimize"
                            visible: !model.IsLauncher
                            icon.name: "window-minimize"
                            onTriggered: tasksModel.requestToggleMinimized(tasksModel.makeModelIndex(taskDelegate.index))
                        }
                        QQC2.MenuSeparator { visible: !model.IsLauncher }
                        QQC2.MenuItem {
                            text: "Close"
                            visible: !model.IsLauncher
                            icon.name: "window-close"
                            onTriggered: tasksModel.requestClose(tasksModel.makeModelIndex(taskDelegate.index))
                        }
                    }

                    // Lazy-loaded live Wayland window thumbnail (only streams while hovered!)
                    Loader {
                        id: thumbLoader
                        active: tipArea.containsMouse && root.thumbnailsEnabled && !model.IsLauncher && model.WinIdList && model.WinIdList.length > 0
                        sourceComponent: thumbPreviewComponent
                    }

                    Component {
                        id: thumbPreviewComponent
                        ColumnLayout {
                            spacing: 8
                            Layout.margins: 8
                            implicitWidth: 248

                            RowLayout {
                                spacing: 8
                                Layout.fillWidth: true
                                Kirigami.Icon {
                                    source: model.decoration
                                    Layout.preferredWidth: 18
                                    Layout.preferredHeight: 18
                                }
                                QQC2.Label {
                                    text: model.display || model.AppName || ""
                                    elide: Text.ElideRight
                                    font.weight: Font.Medium
                                    Layout.fillWidth: true
                                }
                                QQC2.ToolButton {
                                    icon.name: "window-close"
                                    implicitWidth: 22
                                    implicitHeight: 22
                                    onClicked: tasksModel.requestClose(tasksModel.makeModelIndex(taskDelegate.index))
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 140
                                radius: 10
                                color: "#1a1c22"
                                border.color: "#33FFFFFF"
                                border.width: 1
                                clip: true

                                TaskManager.ScreencastingRequest {
                                    id: scReq
                                    uuid: (model.WinIdList && model.WinIdList.length > 0) ? String(model.WinIdList[0]) : ""
                                }

                                PipeWire.PipeWireSourceItem {
                                    anchors.fill: parent
                                    anchors.margins: 2
                                    nodeId: scReq.nodeId
                                    visible: scReq.nodeId > 0
                                }

                                Kirigami.Icon {
                                    anchors.centerIn: parent
                                    width: 48
                                    height: 48
                                    source: model.decoration
                                    visible: scReq.nodeId === 0
                                    opacity: 0.75
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: tasksModel.requestActivate(tasksModel.makeModelIndex(taskDelegate.index))
                                }
                            }
                        }
                    }

                    // Tooltip + Optional Live Wayland Window Thumbnail Preview
                    PlasmaCore.ToolTipArea {
                        id: tipArea
                        anchors.fill: parent
                        location: Plasmoid.location
                        interactive: root.thumbnailsEnabled && !model.IsLauncher
                        mainText: model.display || ""
                        subText: model.AppName && model.AppName !== model.display ? model.AppName : ""
                        icon: model.decoration
                        mainItem: thumbLoader.item

                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton

                            onClicked: (mouse) => {
                                var idx = tasksModel.makeModelIndex(taskDelegate.index)
                                if (mouse.button === Qt.RightButton) {
                                    ctxMenu.popup()
                                    return
                                }
                                if (mouse.button === Qt.MiddleButton) {
                                    if (root.bounceEnabled) bounceAnim.restart()
                                    tasksModel.requestNewInstance(idx)
                                    return
                                }
                                if (model.IsLauncher) {
                                    if (root.bounceEnabled) bounceAnim.restart()
                                    tasksModel.requestActivate(idx)
                                } else if (model.IsActive && !model.IsMinimized) {
                                    tasksModel.requestToggleMinimized(idx)
                                } else {
                                    if (model.IsMinimized && root.bounceEnabled) {
                                        bounceAnim.restart()
                                    }
                                    tasksModel.requestActivate(idx)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
