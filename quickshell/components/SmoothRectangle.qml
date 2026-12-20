import QtQuick
import QtQuick.Shapes
import qs.config

// A rectangle with Apple-style continuous corners (a "squircle").
//
// A plain rounded corner is a quarter circle glued to a straight edge, so the curvature
// jumps at the joint and the eye catches it. Here each corner eases in with a Bézier
// curve, has a shorter circular arc in the middle, and eases out again, so the edge
// bends gradually. `smoothing` sets how long the ease is: 0 is a plain rounded
// rectangle, 0.6 is what iOS uses.
//
// The math follows Figma's corner smoothing (as reimplemented by the figma-squircle library).
// When the shape is too small for the full ease, smoothing shrinks first, so a pill
// (radius = height / 2) stays a regular capsule.
Item {
    id: root

    property color color: Theme.colors.surface
    property real radius: 0
    property real smoothing: Theme.shape.smoothing
    property real borderWidth: 0
    property color borderColor: "transparent"

    // How far a corner may reach along each edge before meeting the next one.
    readonly property real budget: Math.max(0, Math.min(width, height) / 2)
    readonly property real cornerRadius: Math.min(radius, budget)
    readonly property real cornerSmoothing: cornerRadius > 0 ? Math.max(0, Math.min(smoothing, budget / cornerRadius - 1)) : 0

    // Lengths of one corner's pieces, all in pixels (see figma-squircle's getPathParamsForCorner).
    readonly property var corner: {
        const r = cornerRadius;
        const s = cornerSmoothing;
        const toRadians = degrees => degrees * Math.PI / 180;

        const arcDegrees = 90 * (1 - s); // the circular middle of the corner
        const arc = Math.sin(toRadians(arcDegrees / 2)) * r * Math.SQRT2;
        const alpha = (90 - arcDegrees) / 2;
        const p3ToP4 = r * Math.tan(toRadians(alpha / 2));
        const beta = 45 * s;
        const c = p3ToP4 * Math.cos(toRadians(beta));
        const d = c * Math.tan(toRadians(beta));
        const p = Math.min((1 + s) * r, budget); // where the corner starts, measured from the corner
        const b = (p - arc - c - d) / 3;
        const a = 2 * b;
        return { r, arc, a, b, c, d, p };
    }

    // SVG path, drawn clockwise from the end of the top edge. Each corner is:
    // ease-in curve, circular arc, ease-out curve (all relative moves).
    readonly property string path: {
        const w = width;
        const h = height;
        const { r, arc, a, b, c, d, p } = corner;
        if (w <= 0 || h <= 0)
            return "";

        return `M ${w - p} 0`
            + ` c ${a} 0 ${a + b} 0 ${a + b + c} ${d}`
            + ` a ${r} ${r} 0 0 1 ${arc} ${arc}`
            + ` c ${d} ${c} ${d} ${b + c} ${d} ${a + b + c}`
            + ` L ${w} ${h - p}`
            + ` c 0 ${a} 0 ${a + b} ${-d} ${a + b + c}`
            + ` a ${r} ${r} 0 0 1 ${-arc} ${arc}`
            + ` c ${-c} ${d} ${-(b + c)} ${d} ${-(a + b + c)} ${d}`
            + ` L ${p} ${h}`
            + ` c ${-a} 0 ${-(a + b)} 0 ${-(a + b + c)} ${-d}`
            + ` a ${r} ${r} 0 0 1 ${-arc} ${-arc}`
            + ` c ${-d} ${-c} ${-d} ${-(b + c)} ${-d} ${-(a + b + c)}`
            + ` L 0 ${p}`
            + ` c 0 ${-a} 0 ${-(a + b)} ${d} ${-(a + b + c)}`
            + ` a ${r} ${r} 0 0 1 ${arc} ${-arc}`
            + ` c ${c} ${-d} ${b + c} ${-d} ${a + b + c} ${-d}`
            + " Z";
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: root.color
            strokeColor: root.borderWidth > 0 ? root.borderColor : "transparent"
            strokeWidth: root.borderWidth

            PathSvg {
                path: root.path
            }
        }
    }
}
