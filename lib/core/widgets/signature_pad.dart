import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';

/// Free signature pad widget using Flutter Canvas
/// No paid services required - uses native Flutter drawing
class SignaturePad extends StatefulWidget {
  final double width;
  final double height;
  final Color backgroundColor;
  final Color penColor;
  final double strokeWidth;
  final Function(String?)? onSignatureChanged;
  final String? initialSignaturePath;

  const SignaturePad({
    Key? key,
    this.width = 400,
    this.height = 200,
    this.backgroundColor = Colors.white,
    this.penColor = Colors.black,
    this.strokeWidth = 2.0,
    this.onSignatureChanged,
    this.initialSignaturePath,
  }) : super(key: key);

  @override
  State<SignaturePad> createState() => _SignaturePadState();
}

class _SignaturePadState extends State<SignaturePad> {
  List<Offset> _points = [];
  bool _isDrawing = false;
  String? _signaturePath;

  @override
  void initState() {
    super.initState();
    if (widget.initialSignaturePath != null) {
      _signaturePath = widget.initialSignaturePath;
    }
  }

  void _onPanStart(DragStartDetails details) {
    setState(() {
      _isDrawing = true;
      _points = [details.localPosition];
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _points.add(details.localPosition);
    });
  }

  void _onPanEnd(DragEndDetails details) async {
    setState(() {
      _isDrawing = false;
    });
    await _saveSignature();
  }

  Future<void> _saveSignature() async {
    if (_points.isEmpty) return;

    try {
      final pictureRecorder = ui.PictureRecorder();
      final canvas = Canvas(pictureRecorder);
      final paint = Paint()
        ..color = widget.penColor
        ..strokeWidth = widget.strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      // Draw all points
      for (int i = 0; i < _points.length - 1; i++) {
        canvas.drawLine(_points[i], _points[i + 1], paint);
      }

      final picture = pictureRecorder.endRecording();
      final image = await picture.toImage(
        widget.width.toInt(),
        widget.height.toInt(),
      );
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final pngBytes = byteData!.buffer.asUint8List();

      // Save to temporary directory
      final directory = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final file = File('${directory.path}/signature_$timestamp.png');
      await file.writeAsBytes(pngBytes);

      setState(() {
        _signaturePath = file.path;
      });

      widget.onSignatureChanged?.call(_signaturePath);
    } catch (e) {
      debugPrint('Error saving signature: $e');
    }
  }

  void _clearSignature() {
    setState(() {
      _points = [];
      _signaturePath = null;
    });
    widget.onSignatureChanged?.call(null);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        border: Border.all(color: Colors.grey[300]!, width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        children: [
          // Signature canvas
          GestureDetector(
            onPanStart: _onPanStart,
            onPanUpdate: _onPanUpdate,
            onPanEnd: _onPanEnd,
            child: CustomPaint(
              size: Size(widget.width, widget.height),
              painter: _SignaturePainter(
                points: _points,
                penColor: widget.penColor,
                strokeWidth: widget.strokeWidth,
              ),
            ),
          ),
          // Clear button
          Positioned(
            top: 8,
            right: 8,
            child: IconButton(
              icon: const Icon(Icons.clear, size: 20),
              color: Colors.grey[600],
              onPressed: _clearSignature,
              tooltip: 'Clear signature',
            ),
          ),
          // Instructions
          if (_points.isEmpty && _signaturePath == null)
            Center(
              child: Text(
                'Sign here',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 16,
                ),
              ),
            ),
          // Preview if signature exists
          if (_signaturePath != null && _points.isEmpty)
            Positioned.fill(
              child: Image.file(
                File(_signaturePath!),
                fit: BoxFit.contain,
              ),
            ),
        ],
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  final List<Offset> points;
  final Color penColor;
  final double strokeWidth;

  _SignaturePainter({
    required this.points,
    required this.penColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final paint = Paint()
      ..color = penColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (int i = 0; i < points.length - 1; i++) {
      canvas.drawLine(points[i], points[i + 1], paint);
    }
  }

  @override
  bool shouldRepaint(_SignaturePainter oldDelegate) {
    return oldDelegate.points != points;
  }
}

/// Helper function to convert signature path to base64 for API
Future<String?> signatureToBase64(String? signaturePath) async {
  if (signaturePath == null) return null;
  
  try {
    final file = File(signaturePath);
    if (!await file.exists()) return null;
    
    final bytes = await file.readAsBytes();
    return base64Encode(bytes);
  } catch (e) {
    debugPrint('Error converting signature to base64: $e');
    return null;
  }
}

// Use standard base64 encoding from dart:convert
