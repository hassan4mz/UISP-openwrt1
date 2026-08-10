import 'package:flutter/material.dart';

import 'api.dart';
import 'discovery.dart';
import 'models.dart';
import 'utils.dart';

class HomeScreen extends StatefulWidget {
  final OpenwrtApi? api;
  final DiscoveryService? discoveryService;

  const HomeScreen({super.key, this.api, this.discoveryService});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late OpenwrtApi _api;
  late DiscoveryService _discoveryService;
  List<DeviceInfo> _devices = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? HttpOpenwrtApi();
    _discoveryService = widget.discoveryService ?? DiscoveryService(api: _api);
    _discoverDevices();
  }

  Future<void> _discoverDevices() async {
    setState(() => _isLoading = true);
    final devices = await _discoveryService.discover();
    setState(() {
      _devices = devices;
      _isLoading = false;
    });
  }

  void _navigateToAddDevice() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const AddDeviceScreen()),
    );
    if (result != null && result.isNotEmpty) {
      await _discoveryService.probeSingleIp(result);
      await _discoverDevices();
    }
  }

  void _navigateToDeviceDetails(DeviceInfo device) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DeviceDetailsScreen(device: device, api: _api),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('OpenSetup'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _discoverDevices,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _navigateToAddDevice,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _devices.isEmpty
              ? const Center(child: Text('No devices found'))
              : ListView.builder(
                  itemCount: _devices.length,
                  itemBuilder: (context, index) {
                    final device = _devices[index];
                    return ListTile(
                      title: Text(device.hostname),
                      subtitle: Text('${device.model} - ${device.mac}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _navigateToDeviceDetails(device),
                    );
                  },
                ),
    );
  }
}

class AddDeviceScreen extends StatefulWidget {
  const AddDeviceScreen({super.key});

  @override
  State<AddDeviceScreen> createState() => _AddDeviceScreenState();
}

class _AddDeviceScreenState extends State<AddDeviceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ipController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }

  void _save() {
    setState(() => _errorMessage = null);

    if (!_formKey.currentState!.validate()) return;

    final ip = _ipController.text.trim();
    if (!isPrivateIpv4(ip)) {
      setState(() => _errorMessage = 'Invalid private IP address');
      return;
    }

    Navigator.pop(context, ip);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Device')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _ipController,
                decoration: const InputDecoration(
                  labelText: 'IPv4 Address',
                  hintText: 'e.g., 192.168.1.1',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'IP address is required';
                  }
                  if (!isValidIpv4(value.trim())) {
                    return 'Invalid IPv4 format';
                  }
                  return null;
                },
              ),
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _save,
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DeviceDetailsScreen extends StatefulWidget {
  final DeviceInfo device;
  final OpenwrtApi api;

  const DeviceDetailsScreen({super.key, required this.device, required this.api});

  @override
  State<DeviceDetailsScreen> createState() => _DeviceDetailsScreenState();
}

class _DeviceDetailsScreenState extends State<DeviceDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _ssidController;
  late TextEditingController _passwordController;
  late TextEditingController _countryController;
  late TextEditingController _adminHostnameController;
  late TextEditingController _adminPasswordController;
  bool _hideSsid = false;
  String _statusMessage = '';
  bool _isSuccess = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _ssidController = TextEditingController();
    _passwordController = TextEditingController();
    _countryController = TextEditingController(text: 'EG');
    _adminHostnameController = TextEditingController(text: widget.device.hostname);
    _adminPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _ssidController.dispose();
    _passwordController.dispose();
    _countryController.dispose();
    _adminHostnameController.dispose();
    _adminPasswordController.dispose();
    super.dispose();
  }

  Future<void> _applySettings() async {
    setState(() {
      _isLoading = true;
      _statusMessage = '';
    });

    if (!_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Please fix form errors';
        _isSuccess = false;
      });
      return;
    }

    final wifiConfig = WifiConfig(
      ssid: _ssidController.text.trim(),
      password: _passwordController.text,
      hidden: _hideSsid,
      country: _countryController.text.trim().toUpperCase(),
    );

    final adminConfig = AdminConfig(
      hostname: _adminHostnameController.text.trim(),
      adminPassword: _adminPasswordController.text,
    );

    try {
      final baseUri = Uri.parse(widget.device.url);

      final wifiResult = await widget.api.configureWifi(baseUri, wifiConfig);
      if (!wifiResult.success) {
        setState(() {
          _isLoading = false;
          _statusMessage = 'WiFi config failed: ${wifiResult.message}';
          _isSuccess = false;
        });
        return;
      }

      final adminResult = await widget.api.configureAdmin(baseUri, adminConfig);
      if (!adminResult.success) {
        setState(() {
          _isLoading = false;
          _statusMessage = 'Admin config failed: ${adminResult.message}';
          _isSuccess = false;
        });
        return;
      }

      final applyResult = await widget.api.apply(baseUri);
      if (!applyResult.success) {
        setState(() {
          _isLoading = false;
          _statusMessage = 'Apply failed: ${applyResult.message}';
          _isSuccess = false;
        });
        return;
      }

      setState(() {
        _isLoading = false;
        _statusMessage = 'Configuration applied successfully!';
        _isSuccess = true;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Error: $e';
        _isSuccess = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Device Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hostname: ${widget.device.hostname}',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text('MAC: ${widget.device.mac}'),
                    Text('Model: ${widget.device.model}'),
                    Text('OpenWrt Version: ${widget.device.openwrtVersion}'),
                    Text('Setup Mode: ${widget.device.setupMode ? 'Yes' : 'No'}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _ssidController,
                    decoration: const InputDecoration(labelText: 'WiFi SSID'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'SSID is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _passwordController,
                    decoration: const InputDecoration(labelText: 'WiFi Password'),
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Password is required';
                      }
                      if (value.length < 8) {
                        return 'Password must be at least 8 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    title: const Text('Hide SSID'),
                    value: _hideSsid,
                    onChanged: (value) => setState(() => _hideSsid = value ?? false),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _countryController,
                    decoration: const InputDecoration(labelText: 'Country Code'),
                    textCapitalization: TextCapitalization.characters,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Country code is required';
                      }
                      if (value.length != 2) {
                        return 'Use 2-letter country code';
                      }
                      return null;
                    },
                  ),
                  const Divider(height: 32),
                  TextFormField(
                    controller: _adminHostnameController,
                    decoration: const InputDecoration(labelText: 'Admin Hostname'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Hostname is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _adminPasswordController,
                    decoration: const InputDecoration(labelText: 'Admin Password'),
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Admin password is required';
                      }
                      if (value.length < 8) {
                        return 'Password must be at least 8 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _applySettings,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Apply'),
                  ),
                  if (_statusMessage.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 16.0),
                      child: Text(
                        _statusMessage,
                        style: TextStyle(
                          color: _isSuccess
                              ? Colors.green
                              : Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
