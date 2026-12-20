import QtQuick
import QtQuick.Effects
import qs.config

// Like Quickshell's ClippingRectangle, but with continuous (squircle) corners:
// children are cut to the SmoothRectangle's outline.
//
// The content is rendered into a layer and masked by a hidden copy of the shape.
// It stays visible and interactive, so buttons inside keep working.
Item {
    id: root

    property color color: Theme.colors.surface
    property real radius: 0

    default property alias content: content.data

    SmoothRectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.color
    }

    SmoothRectangle {
        id: mask
        anchors.fill: parent
        radius: root.radius
        color: "black"
        visible: false
        layer.enabled: true
    }

    Item {
        id: content
        anchors.fill: parent

        layer.enabled: true
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: mask
            // Soft threshold so the cut edge stays antialiased.
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }
    }
}
