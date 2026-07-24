






import 'package:flutter/material.dart';
import 'package:race_connect/screens/iniciar_carreras/precarrera_screen.dart';
import 'package:race_connect/services/bluetooth_service.dart';
import 'package:race_connect/widgets/core/colors.dart';
import 'package:race_connect/widgets/widgets/status_pill.dart';



class _SensorPanel extends StatelessWidget {
  final int carriles;
  final Map<int, bool> sensorStates;

  
  final BleStatus bleStatus;
  final bool sensorsReady;

  
  final String? bleError;
  final VoidCallback onScan;

  const _SensorPanel({
    required this.carriles,
    required this.sensorStates,
    required this.bleStatus,
    required this.sensorsReady,
    this.bleError,
    required this.onScan,
  });

  

  bool get _isScanning => bleStatus == BleStatus.scanning;
  bool get _isConnecting => bleStatus == BleStatus.connecting;
  bool get _isBusy => _isScanning || _isConnecting;
  bool get _hasError => bleStatus == BleStatus.error || bleError != null;

  

  Color get _pillColor {
    if (sensorsReady) return const Color(0xFF22C55E);
    if (_isConnecting) return const Color(0xFFFF6B35);
    if (_isScanning) return const Color(0xFFFFB800);
    if (_hasError) return RCColors.red;
    final detected = sensorStates.values.where((v) => v).length;
    if (detected > 0) return const Color(0xFF4A9EFF);
    return RCColors.textSecondary;
  }

  String get _pillText {
    if (sensorsReady) return 'Todos listos';
    if (_isConnecting) return 'Conectando...';
    if (_isScanning) return 'Escaneando BLE...';
    if (_hasError) return 'Error BLE';
    final detected = sensorStates.values.where((v) => v).length.clamp(0, carriles);
    if (detected > 0) return '$detected / $carriles detectados';
    return 'Sin conexión';
  }

  

  @override
  Widget build(BuildContext context) {
    final Color borderColor = sensorsReady
        ? const Color(0xFF22C55E).withOpacity(0.4)
        : (_hasError
            ? RCColors.red.withOpacity(0.3)
            : RCColors.cardBorder);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: RCColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.sensors_rounded,
                    color: RCColors.textSecondary, size: 15),
                const SizedBox(width: 6),
                const Text(
                  'SENSORES BLE',
                  style: TextStyle(
                    color: RCColors.textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const Spacer(),
                StatusPill(
                  color: _pillColor,
                  text: _pillText,
                  animated: _isBusy,
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: RCColors.cardBorder),

          
          if (_hasError && bleError != null)
            _ErrorBanner(error: bleError!),

          
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(carriles, (i) {
                    final carril = i + 1;
                    return SensorCard(
                      carril: carril,
                      detected: sensorStates[carril] ?? false,
                      
                      scanning: _isBusy,
                    );
                  }),
                ),

                
                if (!sensorsReady && _isBusy) ...[
                  const SizedBox(height: 12),
                  _HintBanner(isConnecting: _isConnecting),
                ],
              ],
            ),
          ),

          
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: _ScanButton(
              bleStatus: bleStatus,
              sensorsReady: sensorsReady,
              onPressed: onScan,
            ),
          ),
        ],
      ),
    );
  }
}



class _ErrorBanner extends StatelessWidget {
  final String error;
  const _ErrorBanner({required this.error});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: RCColors.red.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: RCColors.red.withOpacity(0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(Icons.error_outline_rounded,
                color: RCColors.red, size: 14),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              error,
              style: const TextStyle(
                color: RCColors.red,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}



class _HintBanner extends StatelessWidget {
  final bool isConnecting;
  const _HintBanner({required this.isConnecting});

  @override
  Widget build(BuildContext context) {
    final color = isConnecting
        ? const Color(0xFFFF6B35)
        : const Color(0xFFFFB800);
    final icon = isConnecting
        ? Icons.bluetooth_connected_rounded
        : Icons.info_outline_rounded;
    final text = isConnecting
        ? 'Estableciendo conexión con el Arduino...'
        : 'Escaneando en busca de sensores BLE...';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: RCColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 10,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}



class _ScanButton extends StatelessWidget {
  final BleStatus bleStatus;
  final bool sensorsReady;
  final VoidCallback onPressed;

  const _ScanButton({
    required this.bleStatus,
    required this.sensorsReady,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bool isScanning = bleStatus == BleStatus.scanning;
    final bool isConnecting = bleStatus == BleStatus.connecting;
    final bool busy = isScanning || isConnecting;
    final bool hasError = bleStatus == BleStatus.error;

    
    final Color bgColor;
    final Color textColor;
    final IconData icon;
    final String label;

    if (sensorsReady) {
      bgColor = const Color(0xFF22C55E).withOpacity(0.12);
      textColor = const Color(0xFF22C55E);
      icon = Icons.check_circle_rounded;
      label = 'Sensores verificados';
    } else if (isConnecting) {
      bgColor = const Color(0xFFFF6B35).withOpacity(0.10);
      textColor = const Color(0xFFFF6B35);
      icon = Icons.bluetooth_connected_rounded; 
      label = 'Conectando al Arduino...';
    } else if (isScanning) {
      bgColor = RCColors.surface;
      textColor = RCColors.textSecondary;
      icon = Icons.radar_rounded; 
      label = 'Escaneando...';
    } else if (hasError) {
      bgColor = RCColors.red.withOpacity(0.10);
      textColor = RCColors.red;
      icon = Icons.refresh_rounded;
      label = 'Reintentar escaneo';
    } else {
      bgColor = RCColors.red.withOpacity(0.10);
      textColor = RCColors.red;
      icon = Icons.bluetooth_searching_rounded;
      label = 'Escanear Sensores';
    }

    final Color borderColor = sensorsReady
        ? const Color(0xFF22C55E).withOpacity(0.3)
        : (busy
            ? RCColors.cardBorder
            : (hasError
                ? RCColors.red.withOpacity(0.4)
                : RCColors.red.withOpacity(0.3)));

    return GestureDetector(
      
      onTap: (!busy && !sensorsReady) ? onPressed : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 40,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (busy)
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: textColor,
                ),
              )
            else
              Icon(icon, color: textColor, size: 16),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: textColor,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}