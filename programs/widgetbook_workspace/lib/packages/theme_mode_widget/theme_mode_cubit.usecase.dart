// programs/widgetbook_workspace/lib/packages/theme_mode_widget/theme_mode_cubit.usecase.dart

import 'package:async_storage/async_storage.dart' show AsyncStorageInMemory;
import 'package:flutter_bloc/flutter_bloc.dart'
    show BlocBuilder, BlocProvider, ReadContext;
import 'package:material_ui/material_ui.dart';
import 'package:theme_mode_widget/theme_mode_widget.dart' show ThemeModeCubit;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/theme_mode_widget/class_stage.dart'
    show ClassStage, FactCard;

/// [ThemeModeCubit] without its widget: a button for every mode, above the
/// state it gives.
@widgetbook.UseCase(name: 'Interactive', type: ThemeModeCubit)
Widget buildThemeModeCubitInteractive(BuildContext context) =>
    BlocProvider<ThemeModeCubit>(
      create: (_) => ThemeModeCubit(storage: AsyncStorageInMemory()),
      child: BlocBuilder<ThemeModeCubit, ThemeMode>(
        builder: (context, mode) => ClassStage(
          children: [
            FactCard(title: 'ThemeModeCubit', facts: {'state': mode.name}),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in ThemeMode.values)
                  OutlinedButton(
                    onPressed: () =>
                        context.read<ThemeModeCubit>().setTheme(option),
                    child: Text('setTheme(${option.name})'),
                  ),
                FilledButton(
                  onPressed: context.read<ThemeModeCubit>().load,
                  child: const Text('load()'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
