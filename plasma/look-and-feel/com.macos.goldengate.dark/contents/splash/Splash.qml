import QtQuick 2.15

Rectangle {
    id: root
    color: "#121317"
    property int stage: 0

    onStageChanged: {
        if (stage >= 1) introAnim.running = true
    }

    Image {
        anchors.fill: parent
        source: "images/background.jpg"
        fillMode: Image.PreserveAspectCrop
        opacity: 0.42
    }

    Item {
        id: content
        anchors.fill: parent
        opacity: 0

        Image {
            id: logo
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -36
            source: "images/logo.svg"
            width: 96
            height: 96
            sourceSize.width: 192
            sourceSize.height: 192
            fillMode: Image.PreserveAspectFit
        }

        // macOS Golden Gate smooth glass boot progress bar
        Rectangle {
            id: progressTrack
            width: 220
            height: 5
            radius: 2.5
            color: "#2EFFFFFF"
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: logo.bottom
            anchors.topMargin: 42
            clip: true

            Rectangle {
                id: progressFill
                height: parent.height
                radius: parent.radius
                color: "#FFFFFF"
                width: Math.min(parent.width, parent.width * Math.max(0.12, root.stage / 6.0))
                Behavior on width {
                    NumberAnimation { duration: 350; easing.type: Easing.OutCubic }
                }
            }
        }
    }

    OpacityAnimator {
        id: introAnim
        target: content
        from: 0
        to: 1
        duration: 600
        easing.type: Easing.OutCubic
    }
}
