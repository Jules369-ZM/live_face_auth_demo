import 'package:live_face_auth/index.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Live Face Auth Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _lastResult;
  Map<String, dynamic>? _detectionMetrics;
  List<Map<String, dynamic>>? _detectionHistory;
  bool _isLoading = false;
  bool _trackStepImages = false;
  bool _showCurrentStep = true;
  bool _isDarkMode = false;
  bool _isEnableSnackBar = true;
  bool _shuffleListWithSmileLast = true;
  bool _startWithInfoScreen = true;
  bool _enableHeadNoddingChallenge = false;
  bool _enableEyeTrackingChallenge = false;
  bool _enableAdaptiveThresholds = false;
  bool _enablePerformanceMode = false;
  bool _enableVoiceGuidance = false;
  bool _enableHapticFeedback = true;
  bool _enableLowLightMode = false;
  double _faceDetectionSensitivity = 0.8;
  bool _enableScreenReaderSupport = false;
  bool _enableHighContrastMode = false;
  double _textScaleFactor = 1.0;
  bool _enableReducedMotion = false;
  String _languageCode = 'en';
  bool _enableScreenWakeLock = true;

  @override
  void initState() {
    super.initState();
    _loadDetectionHistory();
  }

  Future<void> _loadDetectionHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final history = prefs.getStringList('detection_results') ?? [];

      setState(() {
        _detectionHistory = history
            .map((e) => jsonDecode(e) as Map<String, dynamic>)
            .toList();
      });
    } catch (e) {
      debugPrint('Error loading detection history: $e');
    }
  }

  Future<void> _saveDetectionResult(String result) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final timestamp = DateTime.now().toIso8601String();
      final historyItem = {'result': result, 'timestamp': timestamp};

      final history = prefs.getStringList('detection_results') ?? [];
      history.add(jsonEncode(historyItem));

      // Keep only the last 50 entries
      if (history.length > 50) {
        history.removeRange(0, history.length - 50);
      }

      await prefs.setStringList('detection_results', history);

      setState(() {
        _detectionHistory = history
            .map((e) => jsonDecode(e) as Map<String, dynamic>)
            .toList();
      });
    } catch (e) {
      debugPrint('Error saving detection result: $e');
    }
  }

  Future<void> _clearDetectionHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('detection_results');

      setState(() {
        _detectionHistory = null;
      });
    } catch (e) {
      debugPrint('Error clearing detection history: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Face Auth Demo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: Icon(_isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              setState(() {
                _isDarkMode = !_isDarkMode;
              });
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Configuration Options
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Configuration Options',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SwitchListTile(
                        dense: true,
                        title: const Text('Track Step Images'),
                        subtitle: const Text(
                          'Save images for each detection step',
                        ),
                        value: _trackStepImages,
                        onChanged: (value) {
                          setState(() {
                            _trackStepImages = value;
                          });
                        },
                      ),
                      SwitchListTile(
                        dense: true,
                        title: const Text('Show Current Step'),
                        subtitle: const Text('Display current step in UI'),
                        value: _showCurrentStep,
                        onChanged: (value) {
                          setState(() {
                            _showCurrentStep = value;
                          });
                        },
                      ),
                      SwitchListTile(
                        dense: true,
                        title: const Text('Enable Snackbar'),
                        subtitle: const Text('Show success/failure messages'),
                        value: _isEnableSnackBar,
                        onChanged: (value) {
                          setState(() {
                            _isEnableSnackBar = value;
                          });
                        },
                      ),
                      SwitchListTile(
                        dense: true,
                        title: const Text('Shuffle with Smile Last'),
                        subtitle: const Text(
                          'Randomize steps, keep smile last',
                        ),
                        value: _shuffleListWithSmileLast,
                        onChanged: (value) {
                          setState(() {
                            _shuffleListWithSmileLast = value;
                          });
                        },
                      ),
                      SwitchListTile(
                        dense: true,
                        title: const Text('Start with Info Screen'),
                        subtitle: const Text('Show tutorial before starting'),
                        value: _startWithInfoScreen,
                        onChanged: (value) {
                          setState(() {
                            _startWithInfoScreen = value;
                          });
                        },
                      ),
                      SwitchListTile(
                        dense: true,
                        title: const Text('Head Nodding Challenge'),
                        subtitle: const Text(
                          'Include head nodding in detection',
                        ),
                        value: _enableHeadNoddingChallenge,
                        onChanged: (value) {
                          setState(() {
                            _enableHeadNoddingChallenge = value;
                          });
                        },
                      ),
                      SwitchListTile(
                        dense: true,
                        title: const Text('Eye Tracking Challenge'),
                        subtitle: const Text(
                          'Include eye tracking in detection',
                        ),
                        value: _enableEyeTrackingChallenge,
                        onChanged: (value) {
                          setState(() {
                            _enableEyeTrackingChallenge = value;
                          });
                        },
                      ),
                      SwitchListTile(
                        dense: true,
                        title: const Text('Adaptive Thresholds'),
                        subtitle: const Text(
                          'Adjust sensitivity based on conditions',
                        ),
                        value: _enableAdaptiveThresholds,
                        onChanged: (value) {
                          setState(() {
                            _enableAdaptiveThresholds = value;
                          });
                        },
                      ),
                      SwitchListTile(
                        dense: true,
                        title: const Text('Performance Mode'),
                        subtitle: const Text(
                          'Optimize for speed over accuracy',
                        ),
                        value: _enablePerformanceMode,
                        onChanged: (value) {
                          setState(() {
                            _enablePerformanceMode = value;
                          });
                        },
                      ),
                      SwitchListTile(
                        dense: true,
                        title: const Text('Voice Guidance'),
                        subtitle: const Text('Enable audio instructions'),
                        value: _enableVoiceGuidance,
                        onChanged: (value) {
                          setState(() {
                            _enableVoiceGuidance = value;
                          });
                        },
                      ),
                      SwitchListTile(
                        dense: true,
                        title: const Text('Haptic Feedback'),
                        subtitle: const Text('Vibrate on step completion'),
                        value: _enableHapticFeedback,
                        onChanged: (value) {
                          setState(() {
                            _enableHapticFeedback = value;
                          });
                        },
                      ),
                      SwitchListTile(
                        dense: true,
                        title: const Text('Low Light Mode'),
                        subtitle: const Text('Optimize for poor lighting'),
                        value: _enableLowLightMode,
                        onChanged: (value) {
                          setState(() {
                            _enableLowLightMode = value;
                          });
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          children: [
                            const Text('Face Detection Sensitivity: '),
                            Expanded(
                              child: Slider(
                                value: _faceDetectionSensitivity,
                                min: 0.1,
                                max: 1.0,
                                divisions: 9,
                                label: _faceDetectionSensitivity
                                    .toStringAsFixed(1),
                                onChanged: (value) {
                                  setState(() {
                                    _faceDetectionSensitivity = value;
                                  });
                                },
                              ),
                            ),
                            Text(_faceDetectionSensitivity.toStringAsFixed(1)),
                          ],
                        ),
                      ),
                      SwitchListTile(
                        dense: true,
                        title: const Text('Screen Reader Support'),
                        subtitle: const Text(
                          'Enable accessibility for screen readers',
                        ),
                        value: _enableScreenReaderSupport,
                        onChanged: (value) {
                          setState(() {
                            _enableScreenReaderSupport = value;
                          });
                        },
                      ),
                      SwitchListTile(
                        dense: true,
                        title: const Text('High Contrast Mode'),
                        subtitle: const Text(
                          'Enhanced visibility for low vision users',
                        ),
                        value: _enableHighContrastMode,
                        onChanged: (value) {
                          setState(() {
                            _enableHighContrastMode = value;
                          });
                        },
                      ),
                      SwitchListTile(
                        dense: true,
                        title: const Text('Reduced Motion'),
                        subtitle: const Text(
                          'Minimize animations and transitions',
                        ),
                        value: _enableReducedMotion,
                        onChanged: (value) {
                          setState(() {
                            _enableReducedMotion = value;
                          });
                        },
                      ),
                      SwitchListTile(
                        dense: true,
                        title: const Text('Screen Wake Lock'),
                        subtitle: const Text(
                          'Prevent screen from sleeping during verification',
                        ),
                        value: _enableScreenWakeLock,
                        onChanged: (value) {
                          setState(() {
                            _enableScreenWakeLock = value;
                          });
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          children: [
                            const Text('Text Scale: '),
                            Expanded(
                              child: Slider(
                                value: _textScaleFactor,
                                min: 0.8,
                                max: 2.0,
                                divisions: 12,
                                label: '${(_textScaleFactor * 100).toInt()}%',
                                onChanged: (value) {
                                  setState(() {
                                    _textScaleFactor = value;
                                  });
                                },
                              ),
                            ),
                            Text('${(_textScaleFactor * 100).toInt()}%'),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          children: [
                            const Text('Language: '),
                            Expanded(
                              child: DropdownButton<String>(
                                value: _languageCode,
                                isExpanded: true,
                                items: const [
                                  DropdownMenuItem(
                                    value: 'en',
                                    child: Text('English'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'es',
                                    child: Text('Español'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'fr',
                                    child: Text('Français'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'de',
                                    child: Text('Deutsch'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'pt',
                                    child: Text('Português'),
                                  ),
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() {
                                      _languageCode = value;
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Demo Buttons
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Demo Options',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _isLoading ? null : _startBasicDetection,
                        icon: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.face),
                        label: const Text('Basic Liveness Detection'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: _isLoading ? null : _startAdvancedDetection,
                        icon: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.face_retouching_natural),
                        label: const Text('Advanced Detection (with Steps)'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: _isLoading
                            ? null
                            : _startCustomLabelsDetection,
                        icon: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.translate),
                        label: const Text('Custom Labels Detection'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Results Display
              if (_lastResult != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Detection Results',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  _lastResult = null;
                                  _detectionMetrics = null;
                                });
                              },
                              tooltip: 'Clear Results',
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _lastResult!.contains('SUCCESS')
                                ? Colors.green.shade50
                                : Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _lastResult!.contains('SUCCESS')
                                  ? Colors.green.shade200
                                  : Colors.red.shade200,
                            ),
                          ),
                          child: Text(
                            _lastResult!,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              color: _lastResult!.contains('SUCCESS')
                                  ? Colors.green.shade800
                                  : Colors.red.shade800,
                            ),
                          ),
                        ),
                        if (_detectionMetrics != null) ...[
                          const SizedBox(height: 16),
                          const Text(
                            'Performance Metrics',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildMetricsGrid(),
                        ],
                      ],
                    ),
                  ),
                ),

              // Detection History
              if (_detectionHistory != null && _detectionHistory!.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Detection History',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.clear_all),
                              onPressed: () {
                                setState(() {
                                  _detectionHistory = null;
                                });
                                _clearDetectionHistory();
                              },
                              tooltip: 'Clear History',
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 200,
                          child: ListView.builder(
                            itemCount: _detectionHistory!.length,
                            itemBuilder: (context, index) {
                              final item = _detectionHistory![index];
                              final timestamp = item['timestamp'] ?? 'Unknown';
                              final result = item['result'] ?? 'Unknown';
                              final isSuccess = result.contains('SUCCESS');

                              return ListTile(
                                leading: Icon(
                                  isSuccess ? Icons.check_circle : Icons.error,
                                  color: isSuccess ? Colors.green : Colors.red,
                                ),
                                title: Text(
                                  result,
                                  style: TextStyle(
                                    color: isSuccess
                                        ? Colors.green.shade800
                                        : Colors.red.shade800,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                subtitle: Text(
                                  timestamp,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                dense: true,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 16),

              // Info Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'About This Demo',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'This demo showcases the Live Face Auth plugin capabilities including:\n\n'
                        '• Basic liveness detection\n'
                        '• Step-by-step detection with image tracking\n'
                        '• Custom labels and localization support\n'
                        '• Configurable detection parameters\n'
                        '• Dark mode support\n'
                        '• Error handling and user feedback\n'
                        '• New liveness challenges (head nodding, eye tracking)\n'
                        '• Enhanced configuration options\n'
                        '• Performance optimizations\n'
                        '• Adaptive thresholds and sensitivity controls\n'
                        '• Screen wake lock to prevent screen timeout during verification\n'
                        '${kIsWeb ? '• Web platform support (real-time detection with MediaPipe)' : '• Mobile platform support (native ML Kit integration)'}\n\n'
                        '${kIsWeb ? '🌐 Running on Web Platform\nReal-time face detection using MediaPipe Face Mesh with camera access.' : '📱 Running on Mobile Platform\nFull native liveness detection with ML Kit integration.'}',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _startBasicDetection() async {
    if (kIsWeb) {
      await _startWebBasicDetection();
      return;
    }

    setState(() {
      _isLoading = true;
      _lastResult = null;
    });

    try {
      final config = LivenessDetectionConfig(
        startWithInfoScreen: _startWithInfoScreen,
        durationLivenessVerify: 90,
        showDurationUiText: true,
        trackStepImages: false,
        isEnableMaxBrightness: true,
        imageQuality: 85,
        enableAdaptiveThresholds: _enableAdaptiveThresholds,
        enablePerformanceMode: _enablePerformanceMode,
        enableVoiceGuidance: _enableVoiceGuidance,
        enableHapticFeedback: _enableHapticFeedback,
        enableLowLightMode: _enableLowLightMode,
        faceDetectionSensitivity: _faceDetectionSensitivity,
        enableHeadNoddingChallenge: _enableHeadNoddingChallenge,
        enableEyeTrackingChallenge: _enableEyeTrackingChallenge,
        enableScreenReaderSupport: _enableScreenReaderSupport,
        enableHighContrastMode: _enableHighContrastMode,
        textScaleFactor: _textScaleFactor,
        enableReducedMotion: _enableReducedMotion,
        languageCode: _languageCode,
        enableScreenWakeLock: _enableScreenWakeLock,
      );

      final result = await LiveFaceAuth.instance.livenessDetection(
        context: context,
        config: config,
        isEnableSnackBar: _isEnableSnackBar,
        shuffleListWithSmileLast: _shuffleListWithSmileLast,
        showCurrentStep: _showCurrentStep,
        isDarkMode: _isDarkMode,
      );

      if (mounted) {
        final resultText = result != null
            ? 'SUCCESS: Image saved at $result'
            : 'FAILED: Detection timed out or failed';
        setState(() {
          _lastResult = resultText;
        });
        _saveDetectionResult(resultText);
      }
    } catch (e) {
      if (mounted) {
        final errorText = 'ERROR: $e';
        setState(() {
          _lastResult = errorText;
        });
        _saveDetectionResult(errorText);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _startWebBasicDetection() async {
    setState(() {
      _isLoading = true;
      _lastResult = null;
    });

    try {
      // Show web-specific detection dialog
      await _showWebDetectionDialog(
        title: 'Web Liveness Detection',
        content:
            'Starting real-time face detection using MediaPipe.\n\n'
            'This will:\n'
            '• Access your camera\n'
            '• Detect face presence\n'
            '• Perform liveness checks\n'
            '• Capture detection results\n\n'
            'Please allow camera access when prompted.',
      );

      // Use real web detection from the plugin
      final config = {
        'durationLivenessVerify': 45,
        'showDurationUiText': true,
        'enableHeadNoddingChallenge': _enableHeadNoddingChallenge,
        'enableEyeTrackingChallenge': _enableEyeTrackingChallenge,
      };

      final result = await LiveFaceAuthPlatform.instance
          .performWebLivenessDetection(config: config);

      if (mounted) {
        final resultText = result != null
            ? 'SUCCESS: Web liveness detection completed\nResult: $result'
            : 'FAILED: Detection timed out or failed';
        setState(() {
          _lastResult = resultText;
        });
        _saveDetectionResult(resultText);
      }
    } catch (e) {
      if (mounted) {
        final errorText = 'ERROR: $e';
        setState(() {
          _lastResult = errorText;
        });
        _saveDetectionResult(errorText);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _startAdvancedDetection() async {
    if (kIsWeb) {
      await _startWebAdvancedDetection();
      return;
    }

    setState(() {
      _isLoading = true;
      _lastResult = null;
    });

    try {
      final config = LivenessDetectionConfig(
        startWithInfoScreen: _startWithInfoScreen,
        durationLivenessVerify: 90,
        showDurationUiText: true,
        trackStepImages: _trackStepImages,
        isEnableMaxBrightness: true,
        imageQuality: 90,
        enableAdaptiveThresholds: _enableAdaptiveThresholds,
        enablePerformanceMode: _enablePerformanceMode,
        enableVoiceGuidance: _enableVoiceGuidance,
        enableHapticFeedback: _enableHapticFeedback,
        enableLowLightMode: _enableLowLightMode,
        faceDetectionSensitivity: _faceDetectionSensitivity,
        enableHeadNoddingChallenge: _enableHeadNoddingChallenge,
        enableEyeTrackingChallenge: _enableEyeTrackingChallenge,
        enableScreenReaderSupport: _enableScreenReaderSupport,
        enableHighContrastMode: _enableHighContrastMode,
        textScaleFactor: _textScaleFactor,
        enableReducedMotion: _enableReducedMotion,
        languageCode: _languageCode,
        enableScreenWakeLock: _enableScreenWakeLock,
      );

      final result = await LiveFaceAuth.instance
          .livenessDetectionWithStepImages(
            context: context,
            config: config,
            isEnableSnackBar: _isEnableSnackBar,
            shuffleListWithSmileLast: _shuffleListWithSmileLast,
            showCurrentStep: _showCurrentStep,
            isDarkMode: _isDarkMode,
          );

      if (mounted) {
        final resultText = result != null
            ? 'SUCCESS: Final image at ${result.finalImagePath}\n'
                  'Step images captured: ${result.stepImages.length}'
            : 'FAILED: Detection timed out or failed';
        setState(() {
          _lastResult = resultText;
        });
        _saveDetectionResult(resultText);
      }
    } catch (e) {
      if (mounted) {
        final errorText = 'ERROR: $e';
        setState(() {
          _lastResult = errorText;
        });
        _saveDetectionResult(errorText);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _startWebAdvancedDetection() async {
    setState(() {
      _isLoading = true;
      _lastResult = null;
    });

    try {
      await _showWebDetectionDialog(
        title: 'Web Advanced Detection',
        content:
            'Starting advanced real-time face detection with step tracking.\n\n'
            'This will:\n'
            '• Access your camera\n'
            '• Track multiple detection steps\n'
            '• Perform liveness checks (blink, head turns, etc.)\n'
            '• Capture step-by-step results\n\n'
            'Please allow camera access when prompted.',
      );

      // Use real web detection from the plugin with step tracking
      final config = {
        'durationLivenessVerify': 90,
        'showDurationUiText': true,
        'trackStepImages': _trackStepImages,
        'enableHeadNoddingChallenge': _enableHeadNoddingChallenge,
        'enableEyeTrackingChallenge': _enableEyeTrackingChallenge,
      };

      final result = await LiveFaceAuthPlatform.instance
          .performWebLivenessDetection(config: config);

      if (mounted) {
        final resultText = result != null
            ? 'SUCCESS: Web advanced detection completed\nResult: $result\nStep tracking: ${_trackStepImages ? 'Enabled' : 'Disabled'}'
            : 'FAILED: Detection timed out or failed';
        setState(() {
          _lastResult = resultText;
        });
        _saveDetectionResult(resultText);
      }
    } catch (e) {
      if (mounted) {
        final errorText = 'ERROR: $e';
        setState(() {
          _lastResult = errorText;
        });
        _saveDetectionResult(errorText);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _startCustomLabelsDetection() async {
    if (kIsWeb) {
      await _startWebCustomLabelsDetection();
      return;
    }

    setState(() {
      _isLoading = true;
      _lastResult = null;
    });

    try {
      final customLabels = LivenessDetectionLabelModel(
        blink: 'Please blink twice',
        lookUp: 'Look up at the ceiling',
        lookDown: 'Look down at the floor',
        lookRight: 'Turn your head to the right',
        lookLeft: 'Turn your head to the left',
        smile: 'Give us a big smile!',
      );

      final config = LivenessDetectionConfig(
        startWithInfoScreen: _startWithInfoScreen,
        durationLivenessVerify: 90,
        showDurationUiText: true,
        useCustomizedLabel: true,
        customizedLabel: customLabels,
        trackStepImages: _trackStepImages,
        isEnableMaxBrightness: true,
        imageQuality: 85,
        enableAdaptiveThresholds: _enableAdaptiveThresholds,
        enablePerformanceMode: _enablePerformanceMode,
        enableVoiceGuidance: _enableVoiceGuidance,
        enableHapticFeedback: _enableHapticFeedback,
        enableLowLightMode: _enableLowLightMode,
        faceDetectionSensitivity: _faceDetectionSensitivity,
        enableHeadNoddingChallenge: _enableHeadNoddingChallenge,
        enableEyeTrackingChallenge: _enableEyeTrackingChallenge,
        enableScreenReaderSupport: _enableScreenReaderSupport,
        enableHighContrastMode: _enableHighContrastMode,
        textScaleFactor: _textScaleFactor,
        enableReducedMotion: _enableReducedMotion,
        languageCode: _languageCode,
        enableScreenWakeLock: _enableScreenWakeLock,
      );

      final result = await LiveFaceAuth.instance
          .livenessDetectionWithStepImages(
            context: context,
            config: config,
            isEnableSnackBar: _isEnableSnackBar,
            shuffleListWithSmileLast:
                false, // Don't shuffle when using custom labels
            showCurrentStep: _showCurrentStep,
            isDarkMode: _isDarkMode,
          );

      if (mounted) {
        final resultText = result != null
            ? 'SUCCESS: Final image at ${result.finalImagePath}\n'
                  'Step images captured: ${result.stepImages.length}\n'
                  'Used custom labels for instructions'
            : 'FAILED: Detection timed out or failed';
        setState(() {
          _lastResult = resultText;
        });
        _saveDetectionResult(resultText);
      }
    } catch (e) {
      if (mounted) {
        final errorText = 'ERROR: $e';
        setState(() {
          _lastResult = errorText;
        });
        _saveDetectionResult(errorText);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _startWebCustomLabelsDetection() async {
    setState(() {
      _isLoading = true;
      _lastResult = null;
    });

    try {
      await _showWebDetectionDialog(
        title: 'Web Custom Labels Detection',
        content:
            'Starting real-time face detection with custom instructions.\n\n'
            'This will:\n'
            '• Access your camera\n'
            '• Use custom instruction labels\n'
            '• Perform liveness checks with localized guidance\n'
            '• Track detection steps with custom text\n\n'
            'Please allow camera access when prompted.',
      );

      // Use real web detection from the plugin with custom labels
      final config = {
        'durationLivenessVerify': 45,
        'showDurationUiText': true,
        'trackStepImages': _trackStepImages,
        'enableHeadNoddingChallenge': _enableHeadNoddingChallenge,
        'enableEyeTrackingChallenge': _enableEyeTrackingChallenge,
        'languageCode': _languageCode,
      };

      final result = await LiveFaceAuthPlatform.instance
          .performWebLivenessDetection(config: config);

      if (mounted) {
        final resultText = result != null
            ? 'SUCCESS: Web custom labels detection completed\nResult: $result\nLanguage: $_languageCode\nStep tracking: ${_trackStepImages ? 'Enabled' : 'Disabled'}'
            : 'FAILED: Detection timed out or failed';
        setState(() {
          _lastResult = resultText;
        });
        _saveDetectionResult(resultText);
      }
    } catch (e) {
      if (mounted) {
        final errorText = 'ERROR: $e';
        setState(() {
          _lastResult = errorText;
        });
        _saveDetectionResult(errorText);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _showWebDetectionDialog({
    required String title,
    required String content,
  }) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Start Detection'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMetricsGrid() {
    if (_detectionMetrics == null) return const SizedBox.shrink();

    final metrics = _detectionMetrics!;
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 2.5,
      children: [
        _buildMetricCard('Duration', '${metrics['duration'] ?? 'N/A'}ms'),
        _buildMetricCard('Steps', '${metrics['steps'] ?? 'N/A'}'),
        _buildMetricCard('Success Rate', '${metrics['successRate'] ?? 'N/A'}%'),
        _buildMetricCard(
          'Avg Step Time',
          '${metrics['avgStepTime'] ?? 'N/A'}ms',
        ),
      ],
    );
  }

  Widget _buildMetricCard(String title, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
