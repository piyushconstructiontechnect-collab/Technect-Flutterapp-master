import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:fl_chart/fl_chart.dart';

class FunnelChartWidget extends StatelessWidget {
  final List<Map<String, dynamic>> funnelData;

  const FunnelChartWidget({super.key, required this.funnelData});

  @override
  Widget build(BuildContext context) {
    const labels = [
      'Enquiry Received',
      'Lead Captured',
      'Lead Assigned',
      'Lead Contact',
      'Qualified',
      'Convert',
      'Reject',
    ];
    const values = ['1,200', '850', '460', '300', '250', '156', '100'];
    const colors = [
      Color(0xFFFBBF24), // Yellow
      Color(0xFF0284C7), // Blue
      Color(0xFFEC4899), // Pink
      Color(0xFFF97316), // Orange
      Color(0xFF22C55E), // Green
      Color(0xFF8B5CF6), // Purple
      Color(0xFFEAB308), // Gold/Amber
    ];

    // Precisely defined widths for a continuous funnel silhouette
    const List<double> widths = [145.0, 115.0, 95.0, 80.0, 65.0, 50.0, 35.0, 20.0];
    const double segmentHeight = 38.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Conversion Funnel", style: MyTexts.bold18),
              // Container(
              //   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              //   decoration: BoxDecoration(
              //     color: Colors.white,
              //     borderRadius: BorderRadius.circular(20),
              //     border: Border.all(color: Colors.grey.shade200),
              //   ),
              //   child: Row(
              //     mainAxisSize: MainAxisSize.min,
              //     children: [
              //       Text("Monthly", style: MyTexts.medium12.copyWith(color: Colors.grey.shade700)),
              //       const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
              //     ],
              //   ),
              // ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 300,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // 1. Funnel Segments (CustomPainted bodies and rims)
                ...List.generate(labels.length, (index) {
                  final topOffset = index * segmentHeight;
                  final currentWidth = widths[index];
                  final nextWidth = widths[index + 1];

                  return Positioned(
                    top: topOffset,
                    left:
                        (widths[0] - currentWidth) /
                        2, // Centered within widest segment, widest starts at 0
                    width: currentWidth,
                    child: CustomPaint(
                      size: Size(currentWidth, segmentHeight + 8),
                      painter: _FigmaFunnelPainter(
                        color: colors[index],
                        bottomWidth: nextWidth,
                        isTopMost: index == 0,
                      ),
                    ),
                  );
                }),

                // 2. Labels inside the funnel segments
                ...List.generate(labels.length, (index) {
                  final topOffset = index * segmentHeight + 25;
                  final currentWidth = widths[index];
                  return Positioned(
                    top: topOffset,
                    left: (widths[0] - currentWidth) / 2, // Match funnel position
                    width: currentWidth,
                    child: Center(
                      child: Text(
                        labels[index],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 8.5,
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          shadows: [
                            Shadow(color: Colors.black26, offset: Offset(0, 1), blurRadius: 1),
                          ],
                        ),
                      ),
                    ),
                  );
                }),

                // 3. Connecting lines, indicators, and values on the right
                ...List.generate(labels.length, (index) {
                  final topOffset = index * segmentHeight + 16;
                  final currentWidth = widths[index];
                  // Indicators on the RIGHT side, aligned to segment edge
                  final double segmentRightEdge = ((widths[0] - currentWidth) / 2) + currentWidth;
                  const double endXValue = 195.0; // Target point on the right

                  return Positioned(
                    top: topOffset,
                    left: segmentRightEdge,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: (endXValue - segmentRightEdge).clamp(1, 40),
                          height: 1.2,
                          color: colors[index],
                        ),
                        _TriangleIndicator(color: colors[index]),
                        const SizedBox(width: 5),
                        Text(values[index], style: MyTexts.bold14.copyWith(color: colors[index])),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TriangleIndicator extends StatelessWidget {
  final Color color;
  const _TriangleIndicator({required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(6, 6),
      painter: _TrianglePainter(color: color),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  final Color color;
  _TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(size.width, 0)
      ..lineTo(0, size.height / 2)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class _FigmaFunnelPainter extends CustomPainter {
  final Color color;
  final double bottomWidth;
  final bool isTopMost;

  _FigmaFunnelPainter({required this.color, required this.bottomWidth, this.isTopMost = false});

  @override
  void paint(Canvas canvas, Size size) {
    final double topWidth = size.width;
    const double rimHeight = 22.0;

    // 1. Draw tapered body (Trapezoid from top rim to bottom)
    final bodyPath = Path()
      ..moveTo(0, rimHeight / 2)
      ..lineTo(topWidth, rimHeight / 2)
      ..lineTo((topWidth + bottomWidth) / 2, size.height)
      ..lineTo((topWidth - bottomWidth) / 2, size.height)
      ..close();

    final bodyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color, color.withAlpha(210)],
      ).createShader(bodyPath.getBounds());

    canvas.drawPath(bodyPath, bodyPaint);

    // 2. Draw Rim
    final rimRect = Rect.fromLTWH(0, 0, topWidth, rimHeight);

    // Rim Top Shadow (Inner part)
    canvas.drawOval(rimRect, Paint()..color = color.withAlpha(230));

    // Inner depth highlight
    canvas.drawOval(
      Rect.fromLTWH(2, 2, topWidth - 4, rimHeight - 4),
      Paint()..color = Colors.black12,
    );

    // Additional shading on the body to give 3D effect
    final double centerX = topWidth / 2;
    final Rect grayRect = Rect.fromLTRB(
      centerX - topWidth * 0.45,
      rimHeight / 2,
      centerX + topWidth * 0.45,
      size.height,
    );
    canvas.drawPath(
      bodyPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Colors.white24, Colors.transparent, Colors.black12],
          stops: [0.0, 0.5, 1.0],
        ).createShader(grayRect),
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class SourceDistributionWidget extends StatelessWidget {
  const SourceDistributionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Source Distribution", style: MyTexts.bold16),
          Text("Total Leads 2,450", style: MyTexts.regular12.copyWith(color: Colors.black54)),
          const SizedBox(height: 5),
          Center(
            child: SizedBox(
              height: 140,
              width: 140,
              child: Stack(
                children: [
                  PieChart(
                    PieChartData(
                      sectionsSpace: 0,
                      centerSpaceRadius: 44,
                      startDegreeOffset: -90,
                      sections: [
                        PieChartSectionData(
                          value: 42,
                          color: const Color(0xFF1E3A8A),
                          radius: 20,
                          showTitle: false,
                        ),
                        PieChartSectionData(
                          value: 28,
                          color: const Color(0xFF3B82F6),
                          radius: 20,
                          showTitle: false,
                        ),
                        PieChartSectionData(
                          value: 18,
                          color: const Color(0xFF93C5FD),
                          radius: 20,
                          showTitle: false,
                        ),
                        PieChartSectionData(
                          value: 12,
                          color: Colors.grey.shade100,
                          radius: 20,
                          showTitle: false,
                        ),
                      ],
                    ),
                  ),
                  Center(
                    child: Text(
                      "80%",
                      style: MyTexts.bold20.copyWith(color: const Color(0xFF1E3A8A)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildLegendRow("Inbound", "42%", const Color(0xFF1E3A8A)),
          _buildLegendRow("Outbound", "28%", const Color(0xFF3B82F6)),
          _buildLegendRow("Referrals", "18%", const Color(0xFF93C5FD)),
        ],
      ),
    );
  }

  Widget _buildLegendRow(String title, String percent, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Text(title, style: MyTexts.medium12.copyWith(color: Colors.black54)),
          const Spacer(),
          Text(percent, style: MyTexts.bold13.copyWith(color: Colors.black87)),
        ],
      ),
    );
  }
}

class RevenueTrendWidget extends StatelessWidget {
  const RevenueTrendWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      height: 310,
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Revenue Trend", style: MyTexts.bold16),
          const SizedBox(height: 32),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        String text = '';
                        switch (value.toInt()) {
                          case 0:
                            text = 'Week 1';
                          case 1:
                            text = 'Week 2';
                          case 2:
                            text = 'Week 3';
                          case 3:
                            text = 'Week 4';
                        }
                        return SideTitleWidget(
                          meta: meta,
                          child: Text(
                            text,
                            style: MyTexts.regular12.copyWith(color: Colors.black38),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  topTitles: const AxisTitles(),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 1.3),
                      FlSpot(1, 1.2),
                      FlSpot(2, 3.1),
                      FlSpot(2.5, 2.5),
                      FlSpot(3.1, 3.8),
                    ],
                    isCurved: true,
                    curveSmoothness: 0.45,
                    color: const Color(0xFF1E40AF),
                    barWidth: 4,
                    dotData: FlDotData(
                      checkToShowDot: (spot, data) => [0, 1, 2, 3].contains(spot.x.toInt()),
                      getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                        radius: 5.5,
                        color: const Color(0xFF1E40AF),
                        strokeWidth: 2.5,
                        strokeColor: Colors.white,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF1E40AF).withOpacity(0.2),
                          const Color(0xFF1E40AF).withOpacity(0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
