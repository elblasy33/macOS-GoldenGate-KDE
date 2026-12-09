import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: root

    preferredRepresentation: fullRepresentation

    readonly property int baseIconSize: Plasmoid.configuration.iconSize || 40
    readonly property real maxZoom: Plasmoid.configuration.maxScale || 1.42
    readonly property int baseSpacing: Plasmoid.configuration.iconSpacing !== undefined ? Plasmoid.configuration.iconSpacing : 6
    readonly property bool bounceEnabled: Plasmoid.configuration.enableBounce !== undefined ? Plasmoid.configuration.enableBounce : true
    property int hoveredIndex: -1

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
        Layout.minimumWidth: taskRow.implicitWidth + 12
        Layout.preferredWidth: taskRow.implicitWidth + 12
        Layout.minimumHeight: root.baseIconSize + 10
        Layout.preferredHeight: root.baseIconSize + 10
        clip: false

        Row {
            id: taskRow
            anchors.centerIn: parent
            spacing: root.baseSpacing

            Repeater {
                id: taskRepeater
                model: tasksModel

                delegate: Item {
                    id: taskDelegate
                    required property int index
                    required property var model

                    // Parabolic macOS Dock magnification based on distance from hovered icon
                    readonly property int dist: root.hoveredIndex < 0 ? 99 : Math.abs(index - root.hoveredIndex)
                    readonly property real targetScale: {
                        if (dist === 0) return root.maxZoom
                        if (dist === 1) return 1.0 + (root.maxZoom - 1.0) * 0.52
                        if (dist === 2) return 1.0 + (root.maxZoom - 1.0) * 0.18
                        return 1.0
                    }

                    property real iconScale: targetScale
                    Behavior on iconScale {
                        NumberAnimation {
                            duration: 150
                            easing.type: Easing.OutCubic
                        }
                    }

                    width: Math.round(root.baseIconSize * iconScale)
                    height: root.baseIconSize + 8

                    // Upward macOS Dock lift + launch bounce
                    property real bounceOffset: 0
                    SequentialAnimation {
                        id: bounceAnim
                        NumberAnimation { target: taskDelegate; property: "bounceOffset"; to: -14; duration: 130; easing.type: Easing.OutQuad }
                        NumberAnimation { target: taskDelegate; property: "bounceOffset"; to: 0; duration: 150; easing.type: Easing.OutBounce }
                    }

                    Kirigami.Icon {
                        id: appIcon
                        width: root.baseIconSize * taskDelegate.iconScale
                        height: root.baseIconSize * taskDelegate.iconScale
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
                        anchors.bottomMargin: 0
                        width: model.IsActive ? 10 : 4
                        height: 4
                        radius: 2
                        visible: !model.IsLauncher
                        color: model.IsActive ? "#FFFFFF" : "#A0FFFFFF"
                        Behavior on width {
                            NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                        }
                    }

                    // Floating macOS tooltip pill above hovered icon
                    PlasmaCore.ToolTipArea {
                        anchors.fill: parent
                        mainText: model.display || ""
                        subText: model.AppName && model.AppName !== model.display ? model.AppName : ""
                        icon: model.decoration

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton

                            onEntered: root.hoveredIndex = taskDelegate.index
                            onExited: {
                                if (root.hoveredIndex === taskDelegate.index) {
                                    root.hoveredIndex = -1
                                }
                            }

                            onClicked: (mouse) => {
                                var idx = tasksModel.makeModelIndex(taskDelegate.index)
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
