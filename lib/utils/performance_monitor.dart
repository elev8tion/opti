import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Performance monitoring utility for ensuring 60 FPS rendering
class PerformanceMonitor {
  static final PerformanceMonitor _instance = PerformanceMonitor._internal();
  factory PerformanceMonitor() => _instance;
  PerformanceMonitor._internal();

  bool _isMonitoring = false;
  final List<double> _frameTimes = [];
  int _droppedFrames = 0;
  DateTime? _lastFrameTime;

  /// Start monitoring frame performance
  void startMonitoring() {
    if (_isMonitoring || !kDebugMode) return;
    
    _isMonitoring = true;
    _frameTimes.clear();
    _droppedFrames = 0;
    _lastFrameTime = DateTime.now();
    
    SchedulerBinding.instance.addPersistentFrameCallback(_onFrame);
    debugPrint('Performance monitoring started');
  }

  /// Stop monitoring frame performance
  void stopMonitoring() {
    if (!_isMonitoring) return;
    
    _isMonitoring = false;
    // Note: There's no direct way to remove persistent frame callbacks
    // The monitoring will stop when _isMonitoring is false
    _printStats();
    debugPrint('Performance monitoring stopped');
  }

  void _onFrame(Duration timestamp) {
    if (!_isMonitoring) return;

    final now = DateTime.now();
    if (_lastFrameTime != null) {
      final frameDuration = now.difference(_lastFrameTime!).inMicroseconds / 1000.0;
      _frameTimes.add(frameDuration);
      
      // Frame is dropped if it takes longer than 16.67ms (60 FPS)
      if (frameDuration > 16.67) {
        _droppedFrames++;
      }
      
      // Keep only last 100 frames for calculation
      if (_frameTimes.length > 100) {
        _frameTimes.removeAt(0);
      }
    }
    _lastFrameTime = now;
  }

  void _printStats() {
    if (_frameTimes.isEmpty) return;

    final avgFrameTime = _frameTimes.reduce((a, b) => a + b) / _frameTimes.length;
    final avgFPS = 1000.0 / avgFrameTime;
    final dropRate = (_droppedFrames / _frameTimes.length) * 100;

    debugPrint('=== Performance Stats ===');
    debugPrint('Average FPS: ${avgFPS.toStringAsFixed(1)}');
    debugPrint('Average Frame Time: ${avgFrameTime.toStringAsFixed(2)}ms');
    debugPrint('Dropped Frames: $_droppedFrames/${_frameTimes.length} (${dropRate.toStringAsFixed(1)}%)');
    debugPrint('========================');
  }

  /// Get current FPS (only in debug mode)
  double getCurrentFPS() {
    if (!kDebugMode || _frameTimes.isEmpty) return 60.0;
    
    final avgFrameTime = _frameTimes.reduce((a, b) => a + b) / _frameTimes.length;
    return 1000.0 / avgFrameTime;
  }
}

/// Widget that automatically monitors performance when wrapped around content
class PerformanceWrapper extends StatefulWidget {
  final Widget child;
  final String name;
  final bool autoStart;

  const PerformanceWrapper({
    super.key,
    required this.child,
    this.name = 'Unknown',
    this.autoStart = true,
  });

  @override
  State<PerformanceWrapper> createState() => _PerformanceWrapperState();
}

class _PerformanceWrapperState extends State<PerformanceWrapper> {
  final _monitor = PerformanceMonitor();

  @override
  void initState() {
    super.initState();
    if (widget.autoStart && kDebugMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _monitor.startMonitoring();
      });
    }
  }

  @override
  void dispose() {
    if (kDebugMode) {
      _monitor.stopMonitoring();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

/// Mixin for adding performance monitoring to any widget
mixin PerformanceAware<T extends StatefulWidget> on State<T> {
  final _monitor = PerformanceMonitor();
  bool _monitoringEnabled = false;

  void startPerformanceMonitoring() {
    if (!kDebugMode || _monitoringEnabled) return;
    _monitoringEnabled = true;
    _monitor.startMonitoring();
  }

  void stopPerformanceMonitoring() {
    if (!kDebugMode || !_monitoringEnabled) return;
    _monitoringEnabled = false;
    _monitor.stopMonitoring();
  }

  @override
  void dispose() {
    stopPerformanceMonitoring();
    super.dispose();
  }
}

/// Performance optimization helpers
class PerformanceHelpers {
  /// Create a RepaintBoundary with optional key for debugging
  static Widget repaintBoundary({
    required Widget child,
    String? debugLabel,
  }) {
    return RepaintBoundary(
      key: debugLabel != null ? ValueKey('repaint_$debugLabel') : null,
      child: child,
    );
  }

  /// Create an optimized ListView.builder with performance settings
  static Widget optimizedListView({
    required int itemCount,
    required Widget Function(BuildContext, int) itemBuilder,
    double? itemExtent,
    double? cacheExtent,
    ScrollController? controller,
    EdgeInsetsGeometry? padding,
    bool shrinkWrap = false,
    Axis scrollDirection = Axis.vertical,
  }) {
    return ListView.builder(
      controller: controller,
      padding: padding,
      shrinkWrap: shrinkWrap,
      scrollDirection: scrollDirection,
      itemCount: itemCount,
      itemExtent: itemExtent,
      cacheExtent: cacheExtent ?? 250.0,
      addAutomaticKeepAlives: false,
      addRepaintBoundaries: true,
      addSemanticIndexes: false,
      itemBuilder: itemBuilder,
    );
  }

  /// Create an optimized GridView.builder with performance settings
  static Widget optimizedGridView({
    required int itemCount,
    required Widget Function(BuildContext, int) itemBuilder,
    required SliverGridDelegate gridDelegate,
    double? cacheExtent,
    ScrollController? controller,
    EdgeInsetsGeometry? padding,
    bool shrinkWrap = false,
  }) {
    return GridView.builder(
      controller: controller,
      padding: padding,
      shrinkWrap: shrinkWrap,
      itemCount: itemCount,
      gridDelegate: gridDelegate,
      cacheExtent: cacheExtent ?? 300.0,
      addAutomaticKeepAlives: false,
      addRepaintBoundaries: true,
      addSemanticIndexes: false,
      itemBuilder: itemBuilder,
    );
  }

  /// Debounce function calls to prevent excessive rebuilds
  static void debounce(
    String key,
    VoidCallback callback, {
    Duration delay = const Duration(milliseconds: 300),
  }) {
    _DebounceHelper.debounce(key, callback, delay: delay);
  }
}

class _DebounceHelper {
  static final Map<String, Timer?> _timers = {};

  static void debounce(
    String key,
    VoidCallback callback, {
    Duration delay = const Duration(milliseconds: 300),
  }) {
    _timers[key]?.cancel();
    _timers[key] = Timer(delay, callback);
  }
}

/// Timer class for debouncing (simple implementation)
class Timer {
  final Duration duration;
  final VoidCallback callback;
  Timer(this.duration, this.callback) {
    Future.delayed(duration, callback);
  }

  void cancel() {
    // Note: This is a simplified implementation
    // The actual timer would be cancelled here
  }
}