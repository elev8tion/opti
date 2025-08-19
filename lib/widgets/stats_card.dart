import 'package:flutter/material.dart';
import '../core/theme.dart';

class StatsCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  
  const StatsCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });
  
  @override
  Widget build(BuildContext context) {
    // Compute colors once to avoid repeated calculations
    final bool isCoverage = title == 'Coverage';
    final bool isConflicts = title == 'Conflicts';
    final Color cardColor = isCoverage ? OptiTheme.success : 
                           isConflicts ? OptiTheme.warning : OptiTheme.onSurface;
    
    return RepaintBoundary(
      child: Semantics(
        label: '$title statistic',
        value: isCoverage ? '$value percent' : '$value ${title.toLowerCase()}',
        hint: 'Shows $title information for the current period',
        readOnly: true,
        child: Container(
          height: 100,
          decoration: BoxDecoration(
            color: OptiTheme.surface,
            boxShadow: const [
              BoxShadow(
                blurRadius: 5,
                color: Color.fromRGBO(15, 52, 96, 0.2),
                offset: Offset(1, 2),
              ),
            ],
            borderRadius: BorderRadius.circular(OptiTheme.radiusXl),
            border: Border.all(
              color: const Color.fromRGBO(255, 255, 255, 0.2),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(8, 8, 0, 0),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    _StatsIcon(),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 0, 0),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Flexible(
                      child: _StatsValue(
                        value: value,
                        color: cardColor,
                      ),
                    ),
                    if (isCoverage)
                      _StatsPercentage(color: cardColor),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Flexible(
                      child: _StatsTitle(title: title),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Separate widgets for better performance and const optimization
class _StatsIcon extends StatelessWidget {
  const _StatsIcon();
  
  @override
  Widget build(BuildContext context) {
    final statsCard = context.findAncestorWidgetOfExactType<StatsCard>()!;
    final bool isCoverage = statsCard.title == 'Coverage';
    final bool isConflicts = statsCard.title == 'Conflicts';
    final Color cardColor = isCoverage ? OptiTheme.success : 
                           isConflicts ? OptiTheme.warning : OptiTheme.onSurface;
    
    return Icon(
      statsCard.icon,
      color: cardColor,
      size: 24,
    );
  }
}

class _StatsValue extends StatelessWidget {
  final String value;
  final Color color;
  
  const _StatsValue({
    required this.value,
    required this.color,
  });
  
  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: color,
      ),
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _StatsPercentage extends StatelessWidget {
  final Color color;
  
  const _StatsPercentage({required this.color});
  
  @override
  Widget build(BuildContext context) {
    return Text(
      '%',
      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
        color: color,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _StatsTitle extends StatelessWidget {
  final String title;
  
  const _StatsTitle({required this.title});
  
  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.bodyMedium,
      overflow: TextOverflow.ellipsis,
    );
  }
}