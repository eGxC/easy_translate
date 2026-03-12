import 'package:equatable/equatable.dart';

class DetectedText extends Equatable {
  final String text;
  final double confidence;

  const DetectedText({
    required this.text,
    required this.confidence,
  });

  @override
  List<Object?> get props => [text, confidence];
}
