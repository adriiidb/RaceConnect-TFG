import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';


enum BleStatus { idle, scanning, connecting, connected, error, disconnected }



class MyBluetoothService {
  static const int _maxRetries = 3;
  static const Duration _connectTimeout = Duration(seconds: 15);
  static const Duration _retryDelay = Duration(seconds: 2);
  static const Duration _defaultScanTimeout = Duration(seconds: 20);

  BluetoothDevice? connectedDevice;
  final List<StreamSubscription> _subscriptions = [];
  bool servicesDiscovered = false;

  
  final Map<int, bool> _lastSensorStates = {};
  final Map<int, DateTime> _lastSensorActivated = {};

  

  final _sensorController = StreamController<Map<int, bool>>.broadcast();
  Stream<Map<int, bool>> get sensorStream => _sensorController.stream;

  final _statusController = StreamController<BleStatus>.broadcast();
  Stream<BleStatus> get statusStream => _statusController.stream;
  BleStatus _currentStatus = BleStatus.idle;
  BleStatus get currentStatus => _currentStatus;

  final _errorController = StreamController<String>.broadcast();
  Stream<String> get errorStream => _errorController.stream;

  bool get isScanning  => _currentStatus == BleStatus.scanning;
  bool get isConnected => _currentStatus == BleStatus.connected;

  

  void _setStatus(BleStatus status) {
    _currentStatus = status;
    if (!_statusController.isClosed) _statusController.add(status);
  }

  void _emitError(String message) {
    _setStatus(BleStatus.error);
    if (!_errorController.isClosed) _errorController.add(message);
  }

  

  Future<bool> initBluetooth() async {
    try {
      await Permission.bluetoothScan.request();
      await Permission.bluetoothConnect.request();
      await Permission.location.request();

      if (!await FlutterBluePlus.isAvailable) {
        _emitError('Bluetooth no disponible en este dispositivo');
        return false;
      }

      final adapterState = await FlutterBluePlus.adapterState.first;
      if (adapterState != BluetoothAdapterState.on) {
        _emitError('Activa el Bluetooth del dispositivo');
        return false;
      }

      return true;
    } catch (e) {
      _emitError('Error inicializando Bluetooth: $e');
      return false;
    }
  }

  

  Future<void> startScan({Duration timeout = _defaultScanTimeout}) async {
    try {
      
      if (connectedDevice != null) {
        await _ensureDisconnected(connectedDevice!);
        connectedDevice = null;
        servicesDiscovered = false;
      }

      if (FlutterBluePlus.isScanningNow) {
        await FlutterBluePlus.stopScan();
        await Future.delayed(const Duration(milliseconds: 500));
      }

      _setStatus(BleStatus.scanning);
      bool deviceFound = false;

      StreamSubscription? resultSub;
      StreamSubscription? scanStateSub;

      
      resultSub = FlutterBluePlus.scanResults.listen((results) async {
        if (_currentStatus != BleStatus.scanning || deviceFound) return;

        for (final r in results) {
          final dev  = r.device;
          final name = dev.advName.isNotEmpty ? dev.advName : dev.platformName;
          if (name.isNotEmpty) {
            deviceFound = true;
            print('[BLE] Dispositivo encontrado: $name (${dev.remoteId})');
            await FlutterBluePlus.stopScan();
            await resultSub?.cancel();
            await scanStateSub?.cancel();
            await connectToDevice(dev);
            break;
          }
        }
      });
      if (resultSub != null) _subscriptions.add(resultSub);

      
      
      
      
      
      
      
      
      
      bool seenScanning = false;

      scanStateSub = FlutterBluePlus.isScanning.listen((scanning) async {
        if (scanning) {
          seenScanning = true; 
          return;
        }

        
        if (!seenScanning) return;
        if (_currentStatus != BleStatus.scanning || deviceFound) return;

        print('[BLE] Escaneo finalizado sin encontrar dispositivo');
        _emitError(
          'No se encontró sensor BLE. '
          'Verifica que esté encendido y visible.',
        );
        _setStatus(BleStatus.idle);
        await scanStateSub?.cancel();
      });
      if (scanStateSub != null) _subscriptions.add(scanStateSub);

      print('[BLE] Iniciando escaneo con timeout de ${timeout.inSeconds}s');
      await FlutterBluePlus.startScan(timeout: timeout);
    } catch (e) {
      _emitError('Error al escanear: ${_friendlyError(e)}');
    }
  }

  void stopScan() {
    try {
      FlutterBluePlus.stopScan();
    } catch (_) {}
    if (_currentStatus == BleStatus.scanning) {
      _setStatus(BleStatus.idle);
    }
  }

  

  Future<void> _ensureDisconnected(BluetoothDevice device) async {
    try {
      if (device.isConnected) {
        print('[BLE] Desconectando forzado de ${device.advName}');
        await device.disconnect();
      }
    } catch (e) {
      print('[BLE] Error durante desconexión: $e');
    }

    try {
      await device.connectionState
          .firstWhere((s) => s == BluetoothConnectionState.disconnected)
          .timeout(const Duration(seconds: 5));
    } catch (e) {
      print('[BLE] Timeout esperando desconexión: $e');
    }

    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<void> connectToDevice(BluetoothDevice device) async {
    _setStatus(BleStatus.connecting);

    if (device.isConnected) {
      connectedDevice = device;
      servicesDiscovered = false;
      await _safeDiscoverServices(device);
      return;
    }

    
    final connStateSub = device.connectionState.listen((state) {
      print('[BLE] Estado de conexión: $state');
      if (state == BluetoothConnectionState.disconnected &&
          _currentStatus == BleStatus.connected) {
        print('[BLE] Conexión perdida con ${device.advName}');
        _setStatus(BleStatus.disconnected);
        _emitError('Sensor desconectado. Pulsa Escanear para reconectar.');
      }
    });
    _subscriptions.add(connStateSub);

    for (int attempt = 1; attempt <= _maxRetries; attempt++) {
      try {
        print('[BLE] Intento $attempt/$_maxRetries → ${device.advName}');
        await _ensureDisconnected(device);

        await device.connect(
          timeout: _connectTimeout,
          autoConnect: false,
          license: License.free,
        );

        connectedDevice = device;
        servicesDiscovered = false;
        await _safeDiscoverServices(device);
        return;
      } on FlutterBluePlusException catch (e) {
        print('[BLE] Error en intento $attempt: ${e.description}');
        if (attempt == _maxRetries) {
          _emitError(
            'No se pudo conectar al sensor tras $_maxRetries intentos. '
            '${_friendlyError(e)}',
          );
        } else {
          await _ensureDisconnected(device);
          await Future.delayed(_retryDelay);
        }
      } catch (e) {
        print('[BLE] Error inesperado en intento $attempt: $e');
        if (attempt == _maxRetries) {
          _emitError('Error inesperado: ${_friendlyError(e)}');
        } else {
          await _ensureDisconnected(device);
          await Future.delayed(_retryDelay);
        }
      }
    }
  }

  

  Future<void> _safeDiscoverServices(BluetoothDevice device) async {
    if (servicesDiscovered) {
      _setStatus(BleStatus.connected);
      return;
    }
    try {
      print('[BLE] Descubriendo servicios para ${device.advName}...');
      final services = await device.discoverServices();
      print('[BLE] Servicios encontrados: ${services.length}');
      bool hasNotify = false;

      const standardServices = {'1800', '1801', '180a', '180f'};

      for (final service in services) {
        final serviceUuid = service.uuid.toString().toLowerCase();

        if (standardServices.contains(serviceUuid)) {
          print('[BLE] Saltando servicio estándar: $serviceUuid');
          continue;
        }

        print('[BLE] Servicio custom: $serviceUuid '
            '(${service.characteristics.length} characteristics)');

        for (final characteristic in service.characteristics) {
          final charUuid = characteristic.uuid.toString();

          if (characteristic.properties.notify) {
            try {
              print('[BLE] Activando notify en $charUuid');
              await characteristic.setNotifyValue(true);
              final sub = characteristic.lastValueStream.listen(
                _handleCharacteristicValue,
              );
              _subscriptions.add(sub);
              hasNotify = true;
            } catch (e) {
              print('[BLE] Error activando notify en $charUuid: $e');
            }
          }
        }
      }

      servicesDiscovered = true;
      _setStatus(BleStatus.connected);
      print('[BLE] Conectado exitosamente. Notificaciones activas: $hasNotify');

      if (!hasNotify) {
        _emitError(
          'Conectado, pero no se encontraron características notify. '
          'Verifica el firmware del Arduino.',
        );
      }
    } catch (e) {
      print('[BLE] Error descubriendo servicios: $e');
      _emitError('Error descubriendo servicios: ${_friendlyError(e)}');
    }
  }

  

  void _handleCharacteristicValue(List<int> value) {
    if (value.isEmpty) return;
    final raw = String.fromCharCodes(value).trim();
    if (raw.isEmpty) return;

    final now = DateTime.now();
    bool updated = false;

    print('[BLE] Datos recibidos (${value.length} bytes): $raw');

    
    final carrilMatches =
        RegExp(r'CARRIL_(\d+)', caseSensitive: false).allMatches(raw);

    if (carrilMatches.isNotEmpty) {
      print('[BLE] Detectados ${carrilMatches.length} carriles');

      
      for (final idx in _lastSensorStates.keys.toList()) {
        _lastSensorStates[idx] = false;
      }

      for (final match in carrilMatches) {
        final carrilNum = int.tryParse(match.group(1) ?? '') ?? 0;
        if (carrilNum < 1) continue;
        final idx = carrilNum - 1; 
        _lastSensorStates[idx] = true;
        _lastSensorActivated[idx] = now;
        updated = true;
      }
    }

    
    if (!updated) {
      final normalized = raw.replaceAll(RegExp(r'[^01,; ]'), '');
      final tokens = normalized
          .split(RegExp(r'[,; ]+'))
          .where((t) => t.isNotEmpty)
          .toList();

      List<String>? bits;
      if (tokens.isNotEmpty && tokens.every((t) => t == '0' || t == '1')) {
        bits = tokens;
      } else if (RegExp(r'^[01]{1,12}$').hasMatch(raw)) {
        bits = raw.split('');
      }

      if (bits != null) {
        print('[BLE] Interpretados como bits: $bits');

        
        for (final idx in _lastSensorStates.keys.toList()) {
          if (idx >= bits.length) {
            _lastSensorStates[idx] = false;
          }
        }

        for (var i = 0; i < bits.length; i++) {
          final current = bits[i] == '1';
          final prev = _lastSensorStates[i] ?? false;
          final lastAct = _lastSensorActivated[i];
          final cooldown = lastAct == null ||
              now.difference(lastAct) >= const Duration(seconds: 2);
          if (current && !prev && cooldown) _lastSensorActivated[i] = now;
          _lastSensorStates[i] = current;
        }
        updated = true;
      }
    }

    if (updated && !_sensorController.isClosed) {
      final snapshot = Map<int, bool>.from(_lastSensorStates);
      print('[BLE] Estado de sensores actualizado: $snapshot');
      _sensorController.add(snapshot);
    }
  }

  

  void resetSensorStates() {
    _lastSensorStates.clear();
    _lastSensorActivated.clear();
    if (!_sensorController.isClosed) _sensorController.add({});
  }

  

  Future<void> disconnectDevice() async {
    try {
      for (final s in _subscriptions) {
        await s.cancel();
      }
      _subscriptions.clear();
      servicesDiscovered = false;

      if (connectedDevice != null) {
        await connectedDevice!.disconnect();
        connectedDevice = null;
      }
    } catch (e) {
      print('[BLE] Error desconectando: $e');
    } finally {
      _setStatus(BleStatus.idle);
    }
  }

  void dispose() {
    stopScan();
    _sensorController.close();
    _statusController.close();
    _errorController.close();
    for (final s in _subscriptions) {
      s.cancel();
    }
  }

  

  String _friendlyError(dynamic e) {
    if (e is FlutterBluePlusException) {
      if (e.code == 1 || (e.description?.contains('Timed out') ?? false)) {
        return 'Tiempo de espera agotado. '
            'Asegúrate de que el Arduino está encendido y cerca.';
      }
      if (e.code == 133) {
        return 'Error GATT (133). '
            'Reinicia el Bluetooth del móvil y del Arduino.';
      }
      return e.description ?? e.toString();
    }
    return e.toString();
  }
}