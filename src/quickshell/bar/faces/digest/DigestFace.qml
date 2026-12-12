import QtQuick
import "../../../reusables"
import "../../../"
import "../../"

// osm-digest bar module: an icon plus the number of today's new, unread jobs (icon only at zero
// or without data). A click opens the digest panel.
BarFaceBase {
    id: root

    readonly property int count: digestData.newCount
    readonly property bool showCount: count > 0
    readonly property color accent: themeAccent("digest")

    property real lengthPadding: isVertical ? s(isCompact ? 10 : 12) : s(isCompact ? 12 : 14)
    property real targetLength: (isVertical ? digestLayout.implicitHeight : digestLayout.implicitWidth) + (lengthPadding * 2)

    implicitWidth: isVertical ? (parent ? parent.width : 0) : targetLength
    implicitHeight: isVertical ? targetLength : (parent ? parent.height : 0)

    DigestData {
        id: digestData
        active: root.moduleActive
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.togglePanel("digest")
    }

    AxisFlow {
        id: digestLayout
        vertical: root.isVertical
        horizontalItemAlignment: Grid.AlignHCenter
        verticalItemAlignment: Grid.AlignVCenter
        anchors.centerIn: parent
        spacing: root.isVertical ? root.s(root.isCompact ? 2 : 3) : root.s(root.isCompact ? 5 : 6)

        Text {
            text: "󰃖"
            font.family: ThemeBackend.iconFont
            font.pixelSize: root.isVertical ? root.s(root.isCompact ? 16 : 18) : root.s(root.isCompact ? 18 : 20)
            color: root.showCount ? root.accent : ThemeBackend.subtext0
        }

        Text {
            visible: root.showCount
            text: String(root.count)
            font.family: ThemeBackend.fontFamily
            font.pixelSize: root.isVertical ? root.s(root.isCompact ? 11 : 12) : root.s(root.isCompact ? 13 : 14)
            font.bold: true
            color: ThemeBackend.text
        }
    }
}
