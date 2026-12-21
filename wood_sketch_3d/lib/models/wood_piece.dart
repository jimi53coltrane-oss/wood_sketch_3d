class WoodPiece {
  double length;
  double width;
  double thickness;

  double x;
  double y;

  WoodPiece({
    required this.length,
    required this.width,
    required this.thickness,
    this.x = 30,
    this.y = 30,
  });
}
