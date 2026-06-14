import 'package:flutter/material.dart';

class BulbSimulatorScreen extends StatefulWidget {
  const BulbSimulatorScreen({super.key});

  @override
  State<BulbSimulatorScreen> createState() => _BulbSimulatorScreenState();
}

class _BulbSimulatorScreenState extends State<BulbSimulatorScreen> {
  bool _isGatewayOnline = true;
  bool _isCloudConnected = true;
  bool _isManualBypassEnabled = false;
  bool _isAcOn = true;
  bool _isLightsOn = true;
  int _selectedStep = 0;

  final List<_ExecutionStep> _steps = const [
    _ExecutionStep(
      title: '1. Panel installation',
      detail: 'Install the gateway control panel in the outlet electrical room.',
    ),
    _ExecutionStep(
      title: '2. Gateway assembly',
      detail: 'Place the ESP32 gateway, 8DO module, power supply, protection, and communication hardware in the panel.',
    ),
    _ExecutionStep(
      title: '3. Field wiring',
      detail: 'Bring control wiring from AC units and lighting circuits into the panel.',
    ),
    _ExecutionStep(
      title: '4. Output switching',
      detail: 'Use digital outputs to drive relay or contactor coils instead of switching heavy loads directly from the MCU.',
    ),
    _ExecutionStep(
      title: '5. Connectivity',
      detail: 'Connect the gateway over Wi-Fi, Ethernet, or 4G so the dashboard can send commands.',
    ),
    _ExecutionStep(
      title: '6. Logic upload',
      detail: 'Load peak-hour, store-hour, manual override, and weather-based control logic.',
    ),
    _ExecutionStep(
      title: '7. Manual bypass',
      detail: 'Keep MCB/manual bypass available so staff can operate loads even if the network or controller fails.',
    ),
    _ExecutionStep(
      title: '8. Testing and handover',
      detail: 'Verify each output point, confirm dashboard control, and hand over to operations.',
    ),
  ];

  void _toggleCloudConnected(bool value) {
    setState(() {
      _isCloudConnected = value;
      if (!value) {
        _isGatewayOnline = false;
      }
    });
  }

  void _toggleGatewayOnline(bool value) {
    setState(() {
      if (!_isCloudConnected && value) {
        _isCloudConnected = true;
      }
      _isGatewayOnline = value;
      if (!value) {
        _isAcOn = false;
        _isLightsOn = false;
      }
    });
  }

  void _setAc(bool value) {
    setState(() {
      if (_isManualBypassEnabled) {
        _isAcOn = value;
        return;
      }

      if (_isGatewayOnline) {
        _isAcOn = value;
      }
    });
  }

  void _setLights(bool value) {
    setState(() {
      if (_isManualBypassEnabled) {
        _isLightsOn = value;
        return;
      }

      if (_isGatewayOnline) {
        _isLightsOn = value;
      }
    });
  }

  void _toggleManualBypass(bool value) {
    setState(() {
      _isManualBypassEnabled = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('IoT Energy Control Demo'),
          centerTitle: true,
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Architecture'),
              Tab(text: 'Wiring'),
              Tab(text: 'Execution Demo'),
              Tab(text: 'Modules'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Visualize the commercial setup from cloud dashboard down to AC and lighting circuits.',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 20),
                _ArchitectureRail(
                  isCloudConnected: _isCloudConnected,
                  isGatewayOnline: _isGatewayOnline,
                  isAcOn: _isAcOn,
                  isLightsOn: _isLightsOn,
                  isManualBypassEnabled: _isManualBypassEnabled,
                ),
                const SizedBox(height: 20),
                _StatusSummary(
                  isCloudConnected: _isCloudConnected,
                  isGatewayOnline: _isGatewayOnline,
                  isAcOn: _isAcOn,
                  isLightsOn: _isLightsOn,
                  isManualBypassEnabled: _isManualBypassEnabled,
                ),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'This tab explains the module-to-module wiring path used in the quotation, without going into unsafe mains termination detail.',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 20),
                const _WiringFlowCard(
                  title: 'Low-voltage control path',
                  steps: [
                    'ESP32 Gateway receives command from cloud dashboard.',
                    'Gateway sends control signal to the 8DO module.',
                    '8DO output drives an interposing relay or interface stage.',
                    'Relay/interface energizes the DC contactor coil.',
                    'Contactor changes the load state.',
                  ],
                ),
                const SizedBox(height: 16),
                const _WiringFlowCard(
                  title: 'Power switching path',
                  steps: [
                    'Power side stays separate from the ESP32 logic side.',
                    'Contactor power contacts switch AC unit or lighting circuit.',
                    'MCB and protection devices sit in the panel for safety and isolation.',
                    'Manual bypass lets store staff operate loads if automation is unavailable.',
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: const [
                    _ModulePairCard(
                      leftTitle: 'ESP32 Gateway',
                      leftText: '3.3V logic, cloud communication, scheduling, control decisions.',
                      rightTitle: '8DO Module',
                      rightText: 'Output expansion that maps one command channel to one field load.',
                    ),
                    _ModulePairCard(
                      leftTitle: 'Relay Interface',
                      leftText: 'Protects controller side and passes drive signal to switching hardware.',
                      rightTitle: 'DC Contactor',
                      rightText: 'Coil side is low-voltage control, power side switches the real load.',
                    ),
                  ],
                ),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Step through how they would execute the project on site, then try a live control simulation.',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        SwitchListTile(
                          value: _isCloudConnected,
                          onChanged: _toggleCloudConnected,
                          title: const Text('Cloud / Internet Connected'),
                          subtitle: const Text('Represents the dashboard path: Dashboard -> Cloud -> Internet'),
                        ),
                        SwitchListTile(
                          value: _isGatewayOnline,
                          onChanged: _toggleGatewayOnline,
                          title: const Text('ESP32 Gateway Online'),
                          subtitle: const Text('Represents the NTS IIoT panel controller being reachable and healthy'),
                        ),
                        SwitchListTile(
                          value: _isManualBypassEnabled,
                          onChanged: _toggleManualBypass,
                          title: const Text('Manual Bypass Enabled'),
                          subtitle: const Text('Simulates staff using MCB/manual control when automation is not preferred'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Live Load Control', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          value: _isAcOn,
                          onChanged: (_isGatewayOnline || _isManualBypassEnabled) ? _setAc : null,
                          title: const Text('AC Circuit'),
                          subtitle: Text(
                            _isManualBypassEnabled
                                ? 'Manual bypass is active, so staff can operate AC directly.'
                                : 'Controlled through gateway -> 8DO -> relay/contactor path.',
                          ),
                        ),
                        SwitchListTile(
                          value: _isLightsOn,
                          onChanged: (_isGatewayOnline || _isManualBypassEnabled) ? _setLights : null,
                          title: const Text('Lighting Circuit'),
                          subtitle: Text(
                            _isManualBypassEnabled
                                ? 'Manual bypass is active, so staff can operate lighting directly.'
                                : 'Controlled through gateway -> digital output -> switching stage.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Execution Steps', style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),
                ...List.generate(_steps.length, (index) {
                  final step = _steps[index];
                  final isSelected = index == _selectedStep;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        setState(() {
                          _selectedStep = index;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF1F2937)
                              : const Color(0xFF111827),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFFF59E0B)
                                : Colors.white12,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              backgroundColor: isSelected
                                  ? const Color(0xFFF59E0B)
                                  : Colors.white12,
                              foregroundColor: isSelected
                                  ? Colors.black
                                  : Colors.white,
                              child: Text('${index + 1}'),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    step.title,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(step.detail),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Each block below represents a major hardware or software module in the commercial control panel setup.',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 20),
                const _ModuleSpecCard(
                  title: 'ESP32 Gateway Controller',
                  icon: Icons.memory_rounded,
                  bullets: [
                    'Acts as the main control brain.',
                    'Handles dashboard communication and schedule logic.',
                    'Does not directly switch heavy AC loads.',
                  ],
                ),
                const SizedBox(height: 12),
                const _ModuleSpecCard(
                  title: 'Communication Layer',
                  icon: Icons.router_rounded,
                  bullets: [
                    'Can use Wi-Fi, Ethernet, or 4G.',
                    'Connects the outlet panel to the cloud dashboard.',
                    'Enables remote control, logs, and alerts.',
                  ],
                ),
                const SizedBox(height: 12),
                const _ModuleSpecCard(
                  title: '8DO Output Module',
                  icon: Icons.developer_board_rounded,
                  bullets: [
                    'Provides up to eight digital output channels.',
                    'Each output typically maps to one AC or lighting circuit.',
                    'Used to trigger the switching stage.',
                  ],
                ),
                const SizedBox(height: 12),
                const _ModuleSpecCard(
                  title: 'Relay / Contactor Stage',
                  icon: Icons.electrical_services_rounded,
                  bullets: [
                    'Takes the low-voltage control command.',
                    'Uses coils and contacts to switch field loads safely.',
                    'Keeps MCU side isolated from heavy power switching.',
                  ],
                ),
                const SizedBox(height: 12),
                const _ModuleSpecCard(
                  title: 'Power Supply and Protection',
                  icon: Icons.bolt_rounded,
                  bullets: [
                    'Feeds low-voltage electronics inside the panel.',
                    'Works alongside MCBs and breakers.',
                    'Supports controlled startup and maintenance isolation.',
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ArchitectureRail extends StatelessWidget {
  const _ArchitectureRail({
    required this.isCloudConnected,
    required this.isGatewayOnline,
    required this.isAcOn,
    required this.isLightsOn,
    required this.isManualBypassEnabled,
  });

  final bool isCloudConnected;
  final bool isGatewayOnline;
  final bool isAcOn;
  final bool isLightsOn;
  final bool isManualBypassEnabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            _ArchitectureNode(
              title: 'Dashboard',
              subtitle: 'Web / Mobile operations view',
              icon: Icons.space_dashboard_rounded,
              highlight: isCloudConnected,
              tooltip:
                  'Operations team uses this dashboard to send ON/OFF commands, schedules, and overrides.',
            ),
            const _ArrowChip(label: 'Cloud'),
            _ArchitectureNode(
              title: 'NTS Cloud',
              subtitle: 'DevsBot monitoring portal',
              icon: Icons.cloud_done_rounded,
              highlight: isCloudConnected,
              tooltip:
                  'The document describes a centralized cloud application handling control, logging, alerts, trends, and reports.',
            ),
            const _ArrowChip(label: 'Internet'),
            _ArchitectureNode(
              title: 'ESP32 Gateway',
              subtitle: 'NTS IIoT controller panel',
              icon: Icons.memory_rounded,
              highlight: isGatewayOnline,
              tooltip:
                  'This is the ESP32-based gateway called out in the quotation. It handles communication and control logic.',
            ),
          ],
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Icon(Icons.south_rounded, size: 28, color: Colors.white54),
        ),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            _ArchitectureNode(
              title: '8DO Module',
              subtitle: 'Digital outputs for load control',
              icon: Icons.developer_board_rounded,
              highlight: isGatewayOnline,
              tooltip:
                  'The 8DO module provides up to eight digital outputs that drive the switching stage for loads like AC units and lights.',
            ),
            const _ArrowChip(label: 'Relay / Contactor'),
            _ArchitectureNode(
              title: 'Switching Stage',
              subtitle: 'Relay or contactor coils',
              icon: Icons.electrical_services_rounded,
              highlight: isGatewayOnline,
              tooltip:
                  'The MCU does not switch heavy loads directly. It energizes relay or contactor coils, which then switch the real load safely.',
            ),
            const _ArrowChip(label: 'Loads'),
            _ArchitectureNode(
              title: 'Store Loads',
              subtitle: 'AC units and lighting circuits',
              icon: Icons.storefront_rounded,
              highlight: isAcOn || isLightsOn,
              tooltip:
                  'These are the actual electrical loads in the outlet. In the quotation, the proof of concept covers AC and lighting control.',
            ),
          ],
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            _LoadStatusCard(
              title: 'AC Circuit',
              isActive: isAcOn,
              icon: Icons.ac_unit_rounded,
            ),
            _LoadStatusCard(
              title: 'Lighting Circuit',
              isActive: isLightsOn,
              icon: Icons.lightbulb_rounded,
            ),
            _LoadStatusCard(
              title: 'Manual Bypass',
              isActive: isManualBypassEnabled,
              icon: Icons.toggle_on_rounded,
            ),
          ],
        ),
      ],
    );
  }
}

class _ArchitectureNode extends StatelessWidget {
  const _ArchitectureNode({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.highlight,
    required this.tooltip,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool highlight;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 250),
      child: Container(
        width: 190,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: highlight
                ? const [Color(0xFFF59E0B), Color(0xFFFB923C)]
                : const [Color(0xFF1F2937), Color(0xFF111827)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 30, color: highlight ? Colors.black : Colors.white),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: highlight ? Colors.black : Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(
                color: highlight ? Colors.black87 : Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArrowChip extends StatelessWidget {
  const _ArrowChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: const Icon(Icons.arrow_forward_rounded, size: 18),
      label: Text(label),
      backgroundColor: const Color(0xFF111827),
      side: const BorderSide(color: Colors.white12),
    );
  }
}

class _LoadStatusCard extends StatelessWidget {
  const _LoadStatusCard({
    required this.title,
    required this.isActive,
    required this.icon,
  });

  final String title;
  final bool isActive;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive ? const Color(0xFFF59E0B) : Colors.white12,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 30,
            color: isActive ? const Color(0xFFFACC15) : Colors.white54,
          ),
          const SizedBox(height: 10),
          Text(title, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(
            isActive ? 'Active' : 'Inactive',
            style: TextStyle(
              color: isActive ? Colors.greenAccent : Colors.white54,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusSummary extends StatelessWidget {
  const _StatusSummary({
    required this.isCloudConnected,
    required this.isGatewayOnline,
    required this.isAcOn,
    required this.isLightsOn,
    required this.isManualBypassEnabled,
  });

  final bool isCloudConnected;
  final bool isGatewayOnline;
  final bool isAcOn;
  final bool isLightsOn;
  final bool isManualBypassEnabled;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('System Summary', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Text(
              'Path: Dashboard -> Cloud -> Internet -> ESP32 Gateway -> 8DO -> Relay/Contactor -> AC / Lights',
            ),
            const SizedBox(height: 8),
            Text('Cloud connected: ${isCloudConnected ? 'Yes' : 'No'}'),
            Text('Gateway online: ${isGatewayOnline ? 'Yes' : 'No'}'),
            Text('AC load: ${isAcOn ? 'ON' : 'OFF'}'),
            Text('Lighting load: ${isLightsOn ? 'ON' : 'OFF'}'),
            Text('Manual bypass: ${isManualBypassEnabled ? 'Enabled' : 'Disabled'}'),
          ],
        ),
      ),
    );
  }
}

class _ExecutionStep {
  const _ExecutionStep({
    required this.title,
    required this.detail,
  });

  final String title;
  final String detail;
}

class _WiringFlowCard extends StatelessWidget {
  const _WiringFlowCard({
    required this.title,
    required this.steps,
  });

  final String title;
  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...steps.map(
              (step) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Icon(Icons.radio_button_checked, size: 14),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(step)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModulePairCard extends StatelessWidget {
  const _ModulePairCard({
    required this.leftTitle,
    required this.leftText,
    required this.rightTitle,
    required this.rightText,
  });

  final String leftTitle;
  final String leftText;
  final String rightTitle;
  final String rightText;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 360,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Text(leftTitle, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Text(leftText, textAlign: TextAlign.center),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Icon(Icons.south_rounded, color: Colors.white54),
          ),
          Text(rightTitle, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Text(rightText, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _ModuleSpecCard extends StatelessWidget {
  const _ModuleSpecCard({
    required this.title,
    required this.icon,
    required this.bullets,
  });

  final String title;
  final IconData icon;
  final List<String> bullets;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF111827), Color(0xFF1F2937)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFFF59E0B)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...bullets.map(
            (bullet) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• '),
                  Expanded(child: Text(bullet)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
