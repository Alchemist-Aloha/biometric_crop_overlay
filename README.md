# Biometric crop overlay

A Flutter viewport for a fixed-aspect portrait crop. Construct a `BiometricCropController` with the source image dimensions and document ratio, and pass it, an `ImageProvider`, and the document's fractional `CropGuides` to `BiometricCropOverlay`. Pan, pinch, scroll, and arrow keys adjust the crop. Hold Shift to nudge by ten pixels.

The controller returns a crop rectangle in source-image pixels and a clockwise image roll from −180° to +180°. Render by applying the inverse rotation around the rectangle center when sampling the source. `snapToLandmarks` expects an ordered pair of source-space eyes: viewer-left and viewer-right in the upright face. If the source is sideways or upside down, pass its crown-to-chin vector as `headAxis`. The guides are visual aids, not document certification.

## Use from Git

```yaml
dependencies:
  biometric_crop_overlay:
    git: https://github.com/Alchemist-Aloha/biometric_crop_overlay.git
```

Set the controller's `imageSize` to the decoded, orientation-normalized photo dimensions. Give the overlay bounded width and height and dispose the controller with its owning widget.

```dart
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

Run `flutter test` from this repository to check crop geometry.
