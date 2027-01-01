// programs/widgetbook_workspace/lib/packages/haptic_widget/haptic_cubit.usecase.dart

import 'package:async_storage/async_storage.dart' show AsyncStorageInMemory;
import 'package:flutter_bloc/flutter_bloc.dart'
    show BlocBuilder, BlocProvider, ReadContext;
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:haptic_widget/haptic_widget.dart' show HapticCubit;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/haptic_widget/class_stage.dart'
    show ClassStage, FactCard;

/// [HapticCubit] without its widget: choosing an intensity changes the
/// state and the target of [HapticIntensity.primary].
@widgetbook.UseCase(name: 'Interactive', type: HapticCubit)
Widget buildHapticCubitInteractive(BuildContext context) =>
    BlocProvider<HapticCubit>(
      create: (_) => HapticCubit(storage: AsyncStorageInMemory()),
      child: BlocBuilder<HapticCubit, HapticIntensity>(
        builder: (context, intensity) => ClassStage(
          children: [
            FactCard(
              title: 'HapticCubit',
              facts: {
                'state': intensity.name,
                'HapticIntensity.primaryTarget':
                    HapticIntensity.primaryTarget.name,
              },
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in HapticIntensity.values)
                  // The cubit refuses primary, which stands for its state.
                  if (option != HapticIntensity.primary)
                    OutlinedButton(
                      onPressed: () =>
                          context.read<HapticCubit>().setPrimaryHaptic(option),
                      child: Text(option.name),
                    ),
              ],
            ),
          ],
        ),
      ),
    );
