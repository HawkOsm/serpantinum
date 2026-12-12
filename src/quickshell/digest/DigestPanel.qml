import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import "../"
import "../reusables"

// osm-digest panel: the top 20 jobs by score, then certificate sales, news and reminders, from
// today.json. Read-only: a click opens the item's link (http/https only) with xdg-open.
HostedPanel {
    id: window

    readonly property int maxJobs: 20

    readonly property var topJobs: {
        let list = digestData.jobs.slice();
        list.sort((a, b) => {
            let d = (Number(b.score) || 0) - (Number(a.score) || 0);
            if (d !== 0) return d;
            return (b.status === "new" ? 1 : 0) - (a.status === "new" ? 1 : 0);
        });
        return list.slice(0, window.maxJobs);
    }

    function tr(key, fallback) {
        return typeof I18n !== "undefined" ? I18n.t(key, fallback) : fallback;
    }

    function str(v) {
        return (v === undefined || v === null) ? "" : String(v);
    }

    function openUrl(url) {
        let u = window.str(url);
        if (!/^https?:\/\//i.test(u)) return;
        Quickshell.execDetached(["xdg-open", u]);
        window.dismissRequested();
    }

    onVisibleChanged: {
        if (visible) {
            digestData.reload();
            window.scheduleFocus();
        } else {
            window.stopFocusTimer();
        }
    }

    DigestData {
        id: digestData
    }

    component SectionTitle: Text {
        Layout.fillWidth: true
        Layout.topMargin: window.s(10)
        font.family: ThemeBackend.fontFamily
        font.pixelSize: window.s(13)
        font.bold: true
        color: ThemeBackend.subtext0
        textFormat: Text.PlainText
    }

    component Entry: Rectangle {
        id: entry
        property string url: ""
        property string title: ""
        property string meta: ""
        property string detail: ""
        property bool highlight: false
        readonly property bool linked: /^https?:\/\//i.test(entry.url)

        Layout.fillWidth: true
        implicitHeight: entryCol.implicitHeight + window.s(16)
        radius: ThemeBackend.borderRadius
        color: entryMouse.containsMouse && entry.linked
            ? Qt.alpha(ThemeBackend.surface1, 0.7)
            : Qt.alpha(ThemeBackend.surface0, 0.55)

        Rectangle {
            visible: entry.highlight
            width: window.s(3)
            radius: width / 2
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.margins: window.s(6)
            color: ThemeBackend.peach
        }

        ColumnLayout {
            id: entryCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: window.s(14)
            anchors.rightMargin: window.s(10)
            spacing: window.s(2)

            Text {
                Layout.fillWidth: true
                text: entry.title
                textFormat: Text.PlainText
                elide: Text.ElideRight
                font.family: ThemeBackend.fontFamily
                font.pixelSize: window.s(13)
                font.bold: true
                color: ThemeBackend.text
            }

            Text {
                Layout.fillWidth: true
                visible: entry.meta !== ""
                text: entry.meta
                textFormat: Text.PlainText
                elide: Text.ElideRight
                font.family: ThemeBackend.fontFamily
                font.pixelSize: window.s(11)
                color: ThemeBackend.subtext1
            }

            Text {
                Layout.fillWidth: true
                visible: entry.detail !== ""
                text: entry.detail
                textFormat: Text.PlainText
                elide: Text.ElideRight
                maximumLineCount: 1
                font.family: ThemeBackend.fontFamily
                font.pixelSize: window.s(11)
                color: ThemeBackend.subtext0
            }
        }

        MouseArea {
            id: entryMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: entry.linked ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: window.openUrl(entry.url)
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: ThemeBackend.borderRadius
        color: Qt.alpha(ThemeBackend.base, ThemeBackend.elementOpacity)
        clip: true

        WallpaperBlur {
            z: -1
            anchors.fill: parent
            surfaceEnabled: window.visible
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: window.s(16)
            spacing: window.s(8)

            RowLayout {
                Layout.fillWidth: true
                spacing: window.s(10)

                Text {
                    text: "󰃖"
                    font.family: ThemeBackend.iconFont
                    font.pixelSize: window.s(22)
                    color: ThemeBackend.peach
                }

                Text {
                    Layout.fillWidth: true
                    text: window.tr("digest.title", "Digest") + (digestData.date !== "" ? "  ·  " + digestData.date : "")
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    font.family: ThemeBackend.fontFamily
                    font.pixelSize: window.s(16)
                    font.bold: true
                    color: ThemeBackend.text
                }

                Text {
                    visible: digestData.newCount > 0
                    text: digestData.newCount + " " + window.tr("digest.new", "new")
                    textFormat: Text.PlainText
                    font.family: ThemeBackend.fontFamily
                    font.pixelSize: window.s(12)
                    color: ThemeBackend.peach
                }
            }

            Text {
                Layout.fillWidth: true
                visible: !digestData.valid
                text: window.tr("digest.no_data", "No digest data yet (today.json is missing or unreadable).")
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                font.family: ThemeBackend.fontFamily
                font.pixelSize: window.s(12)
                color: ThemeBackend.subtext0
            }

            Flickable {
                id: flick
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: digestData.valid
                clip: true
                contentWidth: width
                contentHeight: listCol.implicitHeight
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                ColumnLayout {
                    id: listCol
                    width: flick.width - window.s(8)
                    spacing: window.s(6)

                    SectionTitle {
                        Layout.topMargin: 0
                        text: window.tr("digest.jobs", "Jobs") + " (" + window.topJobs.length + "/" + digestData.jobs.length + ")"
                    }

                    Repeater {
                        model: window.topJobs
                        delegate: Entry {
                            required property var modelData
                            url: window.str(modelData.url)
                            title: window.str(modelData.title)
                            meta: [window.str(modelData.company), window.str(modelData.location), window.str(modelData.score)]
                                .filter(x => x !== "").join("  ·  ")
                            detail: window.str(modelData.why)
                            highlight: modelData.status === "new" && !modelData.read
                        }
                    }

                    SectionTitle {
                        visible: digestData.certs.length > 0
                        text: window.tr("digest.certs", "Certificate sales")
                    }

                    Repeater {
                        model: digestData.certs
                        delegate: Entry {
                            required property var modelData
                            url: window.str(modelData.url)
                            title: window.str(modelData.title)
                            meta: window.str(modelData.ends) !== "" ? window.tr("digest.ends", "ends") + " " + window.str(modelData.ends) : ""
                            detail: Array.isArray(modelData.codes) ? modelData.codes.join(", ") : window.str(modelData.codes)
                        }
                    }

                    SectionTitle {
                        visible: digestData.news.length > 0
                        text: window.tr("digest.news", "News")
                    }

                    Repeater {
                        model: digestData.news
                        delegate: Entry {
                            required property var modelData
                            url: window.str(modelData.url)
                            title: window.str(modelData.title)
                            detail: window.str(modelData.summary)
                        }
                    }

                    SectionTitle {
                        visible: digestData.reminders.length > 0
                        text: window.tr("digest.reminders", "Reminders")
                    }

                    Repeater {
                        model: digestData.reminders
                        delegate: Entry {
                            required property var modelData
                            url: window.str(modelData.url)
                            title: window.str(modelData.name)
                            meta: window.str(modelData.url)
                        }
                    }
                }
            }
        }
    }
}
