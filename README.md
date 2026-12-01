# Biometric crop overlay

A Flutter viewport for a fixed-aspect portrait crop. Construct a `BiometricCropController` with the source image dimensions and document ratio, and pass it, an `ImageProvider`, and the document's fractional `CropGuides` to `BiometricCropOverlay`. Pan, pinch, scroll, and arrow keys adjust the crop. Hold Shift to nudge by ten pixels.

The controller returns a crop rectangle in source-image pixels and a clockwise image roll from −180° to +180°. Render by applying the inverse rotation around the rectangle center when sampling the source. `snapToLandmarks` expects an ordered pair of source-space eyes: viewer-left and viewer-right in the upright face. If the source is sideways or upside down, pass its crown-to-chin vector as `headAxis`. The guides are visual aids, not document certification.

## Install

```sh
flutter pub add biometric_crop_overlay
```

Set the controller's `imageSize` to the decoded, orientation-normalized photo dimensions. Give the overlay bounded width and height and dispose the controller with its owning widget.

```dart
import 'package:biometric_crop_overlay/biometric_crop_overlay.dart';
import 'package:flutter/widgets.dart';

// In the widget that owns the crop:
final controller = BiometricCropController(
  imageSize: const Size(1200, 1600),
  aspectRatio: 35 / 45,
);

final crop = BiometricCropOverlay(
  controller: controller,
  image: const AssetImage('assets/portrait.jpg'),
  guides: const CropGuides(
    headMin: .70,
    headMax: .80,
    eyeMinFromBottom: 23 / 45,
    eyeMaxFromBottom: 35 / 45,
  ),
);
```

## Try the example

The web example uses a generated portrait, with pan, zoom, and a free-angle
rotation slider. From the package checkout:

```sh
cd example
flutter run -d chrome
```

Run `flutter test` from the package root to check crop geometry.
