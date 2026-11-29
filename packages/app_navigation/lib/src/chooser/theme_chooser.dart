// packages/app_navigation/lib/src/chooser/theme_chooser.dart

// import 'dart:async';

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';

// /// Signature for a callback that returns a navigation widget given
// /// the current [BuildContext].
// typedef ThemeChooserCallback = Widget Function(BuildContext context);

// /// {@template navigation_chooser}
// /// Executes [chooser] to build and return the active navigation screen.
// ///
// /// Handles restoring theme state and delegates the entire navigation widget
// /// selection to the provided callback.
// /// {@endtemplate}
// ///
// class ThemeChooser extends StatelessWidget {
//   /// {@macro navigation_chooser}
//   const ThemeChooser({
//     required this.chooser,
//     super.key,
//   });

//   /// The function invoked to resolve and construct the navigation screen.
//   final ThemeChooserCallback chooser;

//   @override
//   Widget build(BuildContext context) {
//     unawaited(context.read<ThemeCubit>().restore());
//     return chooser(context);
//   }
// }
