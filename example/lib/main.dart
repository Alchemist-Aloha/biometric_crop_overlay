import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:biometric_crop_overlay/biometric_crop_overlay.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final portrait = MemoryImage(await _drawPortrait());
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Biometric crop example',
      theme: ThemeData(colorSchemeSeed: const Color(0xff2b5b84)),
      home: _CropExample(portrait: portrait),
    ),
  );
}

const _sourceSize = Size(400, 500);

class _CropExample extends StatefulWidget {
  const _CropExample({required this.portrait});

  final ImageProvider portrait;

  @override
  State<_CropExample> createState() => _CropExampleState();
}

class _CropExampleState extends State<_CropExample> {
  final _controller = BiometricCropController(
    imageSize: _sourceSize,
    aspectRatio: 35 / 45,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Biometric crop example')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '35 × 45 mm · Generated illustration\n'
                  'Drag to position. Pinch or scroll to zoom.',
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: BiometricCropOverlay(
                    controller: _controller,
                    image: widget.portrait,
                    guides: const CropGuides(
                      headMin: .60,
                      headMax: .75,
                      eyeMinFromBottom: .45,
                      eyeMaxFromBottom: .60,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) {
                    final roll = _controller.value.rollDegrees;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Rotation: ${roll.toStringAsFixed(1)}°'),
                        Slider(
                          min: -180,
                          max: 180,
                          value: roll,
                          semanticFormatterCallback: (value) =>
                              '${value.toStringAsFixed(1)} degrees rotation',
                          onChanged: _controller.setRollDegrees,
                        ),
                      ],
                    );
                  },
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton(
                    onPressed: _controller.reset,
                    child: const Text('Reset crop'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

Future<Uint8List> _drawPortrait() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final paint = Paint();
  void oval(double x, double y, double w, double h, Color color) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: w, height: h),
      paint..color = color,
    );
  }

  canvas.drawColor(const Color(0xffdfd9d0), BlendMode.src);
  oval(200, 460, 320, 225, const Color(0xff274154));
  oval(200, 349, 78, 110, const Color(0xffb07b62));
  oval(200, 209, 199, 265, const Color(0xff38302d));
  oval(200, 226, 159, 223, const Color(0xffd3a187));
  oval(169, 213, 15, 9, const Color(0xff3b2926));
  oval(231, 213, 15, 9, const Color(0xff3b2926));
  oval(200, 274, 42, 5, const Color(0xff875747));
  final picture = recorder.endRecording();
  try {
    final image = await picture.toImage(
      _sourceSize.width.toInt(),
      _sourceSize.height.toInt(),
    );
    try {
      final png = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      return png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes);
    } finally {
      image.dispose();
    }
  } finally {
    picture.dispose();
  }
}
