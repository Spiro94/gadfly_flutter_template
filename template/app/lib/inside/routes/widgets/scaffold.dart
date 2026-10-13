import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../util/breakpoints.dart';

class Routes_Scaffold extends StatelessWidget {
  const Routes_Scaffold({
    required this.breakpointType,
    required this.scaffold,
    super.key,
  });

  final InsideUtil_BreakpointType breakpointType;
  final FScaffold scaffold;

  @override
  Widget build(BuildContext context) {
    final horizontalInset = InsideUtil_Breakpoints.getHorizontalInset(
      breakpointType: breakpointType,
      context: context,
    );

    final bacgkroundColor = context.theme.scaffoldStyle.backgroundColor;

    return Stack(
      children: [
        // Fill the gutters around constrained content (wide screens, e.g.
        // iPad); otherwise they show the black window behind.
        Positioned.fill(child: ColoredBox(color: bacgkroundColor)),
        Positioned.fill(
          left: horizontalInset,
          right: horizontalInset,
          child: Scaffold(
            backgroundColor: bacgkroundColor,
            body: SafeArea(top: false, child: scaffold),
          ),
        ),
      ],
    );
  }
}
