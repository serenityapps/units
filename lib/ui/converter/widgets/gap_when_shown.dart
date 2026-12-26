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
  RenderObject createRenderObject(BuildContext context) => _RenderGap(gap);

  @override
  void updateRenderObject(BuildContext context, _RenderGap renderObject) {
    renderObject.gap = gap;
  }
}

class _RenderGap extends RenderShiftedBox {
  _RenderGap(this._gap) : super(null);

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(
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
