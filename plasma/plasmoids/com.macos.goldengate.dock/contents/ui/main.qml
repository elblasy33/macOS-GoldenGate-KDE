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

    readonly property int baseIconSize: Plasmoid.configuration.iconSize || 40
    readonly property real maxZoom: Plasmoid.configuration.maxScale || 1.45
    readonly property real zoomRangeIcons: Plasmoid.configuration.zoomRange || 2.6
    readonly property int animMs: Plasmoid.configuration.animDuration || 110
    readonly property int baseSpacing: Plasmoid.configuration.iconSpacing !== undefined ? Plasmoid.configuration.iconSpacing : 6
    readonly property bool bounceEnabled: Plasmoid.configuration.enableBounce !== undefined ? Plasmoid.configuration.enableBounce : true
    readonly property bool thumbnailsEnabled: Plasmoid.configuration.showThumbnails !== undefined ? Plasmoid.configuration.showThumbnails : true

    // Continuous cursor X tracking across the entire Dock for silky cosine-wave magnification
    property bool mouseInside: false
    property real dockMouseX: -1000
    readonly property real effectRadius: Math.max(60, (baseIconSize + baseSpacing) * zoomRangeIcons)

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
        Layout.minimumWidth: taskRow.implicitWidth + 14
        Layout.preferredWidth: taskRow.implicitWidth + 14
        Layout.fillHeight: true
        Layout.minimumHeight: root.baseIconSize + 10
        clip: false

        // Continuous hover tracker across the whole row (prevents gaps/snapping between icons)
        HoverHandler {
            id: rowHover
            onHoveredChanged: {
                root.mouseInside = hovered
                if (!hovered) root.dockMouseX = -1000
            }
            onPointChanged: {
                if (hovered) {
                    var pt = taskRow.mapFromItem(dockContainer, point.position.x, point.position.y)
                    root.dockMouseX = pt.x
                }
            }
        }

        Row {
            id: taskRow
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 4
            spacing: root.baseSpacing

            Repeater {
                id: taskRepeater
                model: tasksModel

                delegate: Item {
                    id: taskDelegate
                    required property int index
                    required property var model

                    // Smooth continuous cosine-squared bell curve based on exact pixel distance
                    readonly property real itemCenterX: x + width * 0.5
                    readonly property real normDist: root.mouseInside
                        ? Math.min(1.0, Math.abs(root.dockMouseX - itemCenterX) / root.effectRadius)
                        : 1.0
                    readonly property real wave: root.mouseInside ? Math.cos(normDist * Math.PI * 0.5) : 0.0
                    readonly property real targetScale: root.maxZoom <= 1.01
                        ? 1.0
                        : 1.0 + (root.maxZoom - 1.0) * (wave * wave)

                    property real iconScale: targetScale
                    Behavior on iconScale {
                        NumberAnimation {
                            duration: root.animMs
                            easing.type: Easing.OutCubic
                        }
                    }

                    width: Math.round(renderedSize)
                    height: dockContainer.height

                    readonly property real maxAllowedSize: Math.max(44, dockContainer.height - 6)
                    readonly property real renderedSize: Math.min(root.baseIconSize * iconScale, maxAllowedSize)
                    readonly property real maxBounce: Math.max(0, maxAllowedSize - renderedSize)

                    // Upward macOS launch bounce (clamped inside Wayland panel surface so never clipped!)
                    property real bounceOffset: 0
                    SequentialAnimation {
                        id: bounceAnim
                        NumberAnimation { target: taskDelegate; property: "bounceOffset"; to: -Math.min(12, taskDelegate.maxBounce); duration: 130; easing.type: Easing.OutQuad }
                        NumberAnimation { target: taskDelegate; property: "bounceOffset"; to: 0; duration: 160; easing.type: Easing.OutBounce }
                    }

                    Kirigami.Icon {
                        id: appIcon
                        width: taskDelegate.renderedSize
                        height: taskDelegate.renderedSize
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: runningDot.top
                        anchors.bottomMargin: 3 - taskDelegate.bounceOffset
                        source: model.decoration
                        smooth: true
                    }

                    // macOS running / active indicator dot
                    Rectangle {
                        id: runningDot
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        width: model.IsActive ? 10 : 4
                        height: 4
                        radius: 2
                        visible: !model.IsLauncher
                        color: model.IsActive ? "#FFFFFF" : "#A6FFFFFF"
                        Behavior on width {
                            NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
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
