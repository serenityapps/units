import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Puts [gap] above [child] only while the child takes up space, so a slot
/// that is usually empty (the supporter card, F15) doesn't move the layout.
class GapWhenShown extends SingleChildRenderObjectWidget {
  const GapWhenShown({
    required this.gap,
    required Widget super.child,
    super.key,
  });

  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderGapWhenShown(gap);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderGapWhenShown renderObject,
  ) {
    renderObject.gap = gap;
  }
}

/// [GapWhenShown]'s render box: lays the child out and adds the gap above it
/// only when the child has height.
class RenderGapWhenShown extends RenderShiftedBox {
  RenderGapWhenShown(this._gap) : super(null);

  double _gap;
  double get gap => _gap;
  set gap(double value) {
    if (value == gap) return;
    _gap = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child!
      ..layout(
        BoxConstraints(
          minWidth: constraints.minWidth,
          maxWidth: constraints.maxWidth,
          maxHeight: constraints.maxHeight,
        ),
        parentUsesSize: true,
      );
    final shown = child.size.height > 0;
    final top = shown ? _gap : 0.0;
    (child.parentData! as BoxParentData).offset = Offset(0, top);
    size = constraints.constrain(
      Size(child.size.width, shown ? child.size.height + top : 0),
    );
  }
}
