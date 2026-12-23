import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdb_shuttle_mobile/core/core.dart';
import 'package:tdb_shuttle_mobile/features/shell/presentation/bloc/shell_bloc.dart';

class ShellHomeScreen extends StatefulWidget {
  const ShellHomeScreen({super.key});

  @override
  State<ShellHomeScreen> createState() => _ShellHomeScreenState();
}

class _ShellHomeScreenState extends State<ShellHomeScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocBuilder<ShellBloc, ShellState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppAppBar(
            title: l10n.appTitle,
            actions: <Widget>[
              IconButton(
                tooltip: l10n.selectLanguage,
                icon: const Icon(Icons.translate_rounded),
                onPressed: () => LanguagePickerSheet.show(
                  context,
                  title: l10n.selectLanguage,
                ),
              ),
              IconButton(
                icon: Icon(
                  context.isDark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                ),
                onPressed: () => context.read<ThemeCubit>().toggleLightDark(),
              ),
            ],
          ),
          body: Column(
            children: <Widget>[
              OfflineBanner(
                isOffline: state.isSimulatedOffline,
                message: l10n.offlineBannerMessage,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(DesignTokens.spaceLg),
                  children: <Widget>[
                    AppSectionHeader(
                      icon: Icons.directions_bus_filled_rounded,
                      title: l10n.appTitle,
                      subtitle:
                          'BLoC Clean Architecture + In-Memory Unreliable Mock API (200–1500 ms)',
                      badgeText: '${state.totalRequests} reqs',
                    ),
                    AppLuxuryRowCard(
                      child: Row(
                        children: <Widget>[
                          const AppInitialsAvatar(name: 'TDB Shuttle'),
                          const SizedBox(width: DesignTokens.spaceMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'In-Memory Mock Network',
                                  style: context.textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  state.health != null
                                      ? 'Last latency: ${state.health!.latencyMs} ms • Failures: ${state.failedRequests}'
                                      : 'Simulating 200–1500 ms random latency',
                                  style: context.textTheme.bodySmall?.copyWith(
                                    color: context.colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AppStatusBadge(
                            status: state.status.isFailure
                                ? 'Failed'
                                : (state.health?.status ?? 'Pending'),
                          ),
                        ],
                      ),
                    ),
                    if (state.status.isFailure && state.errorMessage != null)
                      AppErrorBanner(message: state.errorMessage!),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          AppDatePicker(
                            label: 'Schedule Date',
                            selectedDate: _selectedDate,
                            onDateSelected: (picked) {
                              if (picked != null) {
                                setState(() => _selectedDate = picked);
                              }
                            },
                          ),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              'Simulate Offline Network',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            value: state.isSimulatedOffline,
                            onChanged: (value) => context.read<ShellBloc>().add(
                              ShellOfflineToggled(isOffline: value),
                            ),
                          ),
                          const SizedBox(height: DesignTokens.spaceSm),
                          AppButton(
                            label: 'Ping Mock API (200–1500 ms)',
                            icon: Icons.network_check_rounded,
                            isLoading: state.status.isLoading,
                            onPressed: () => context.read<ShellBloc>().add(
                              const ShellPingRequested(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
