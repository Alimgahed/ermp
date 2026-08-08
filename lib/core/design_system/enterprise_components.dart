import 'package:flutter/material.dart';

import '../ui.dart';

class EnterpriseHero extends StatelessWidget {
  const EnterpriseHero({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            const Color(0xff1E3A8A).withValues(alpha: 0.95),
            const Color(0xff0F172A).withValues(alpha: 0.98),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        image: const DecorationImage(
          image: AssetImage('assets/images/hero_building_bg.jpg'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(Colors.black12, BlendMode.darken),
          opacity: 0.35,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            bottom: 0,
            top: 0,
            child: Opacity(
              opacity: 0.5,
              child: Image.asset(
                'assets/branding/cchf_57357_logo.jpeg',
                fit: BoxFit.contain,
                colorBlendMode: BlendMode.screen,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.5,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white.withValues(alpha: 0.8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class EnterpriseKPICard extends StatefulWidget {
  const EnterpriseKPICard({
    super.key,
    required this.title,
    required this.value,
    this.trend,
    this.trendUp = true,
    required this.icon,
    required this.onTap,
    this.sparklineData,
  });

  final String title;
  final String value;
  final String? trend;
  final bool trendUp;
  final IconData icon;
  final VoidCallback onTap;
  final List<double>? sparklineData;

  @override
  State<EnterpriseKPICard> createState() => _EnterpriseKPICardState();
}

class _EnterpriseKPICardState extends State<EnterpriseKPICard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _hovering ? 0.08 : 0.03),
                blurRadius: _hovering ? 20 : 10,
                offset: _hovering ? const Offset(0, 8) : const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: _hovering
                  ? const Color(0xff1D4ED8).withValues(alpha: 0.3)
                  : const Color(0xffdce4e8),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xff1D4ED8).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.icon,
                      color: const Color(0xff1D4ED8),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xff455964),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              AnimatedCounter(
                value:
                    double.tryParse(
                      widget.value.replaceAll(RegExp(r'[^0-9.]'), ''),
                    ) ??
                    0,
                prefix: widget.value.replaceAll(
                  RegExp(r'[0-9.]'),
                  '',
                ), // Extract prefix if any
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: Color(0xff17252e),
                ),
              ),
              if (widget.sparklineData != null) ...[
                const SizedBox(height: 12),
                MiniSparkline(
                  data: widget.sparklineData!,
                  color: widget.trendUp
                      ? const Color(0xff137348)
                      : const Color(0xffb42318),
                ),
              ],
              const SizedBox(height: 8),
              if (widget.trend != null)
                Row(
                  children: [
                    Icon(
                      widget.trendUp
                          ? Icons.arrow_upward
                          : Icons.arrow_downward,
                      size: 14,
                      color: widget.trendUp
                          ? const Color(0xff137348)
                          : const Color(0xffb42318),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.trend!,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: widget.trendUp
                            ? const Color(0xff137348)
                            : const Color(0xffb42318),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'from last week',
                      style: TextStyle(fontSize: 13, color: Color(0xff667983)),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class EnterpriseSection extends StatelessWidget {
  const EnterpriseSection({
    super.key,
    required this.title,
    this.action,
    required this.child,
  });

  final String title;
  final Widget? action;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xffdce4e8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xff17252e),
                    ),
                  ),
                ),
                ?action,
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xffdce4e8)),
          child,
        ],
      ),
    );
  }
}

class EnterpriseStatusChip extends StatefulWidget {
  const EnterpriseStatusChip({
    super.key,
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  State<EnterpriseStatusChip> createState() => _EnterpriseStatusChipState();
}

class _EnterpriseStatusChipState extends State<EnterpriseStatusChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: widget.color.withValues(
              alpha: 0.1 + (_controller.value * 0.05),
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: widget.color.withValues(
                alpha: 0.2 + (_controller.value * 0.2),
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: _controller.value * 0.15),
                blurRadius: 8,
                spreadRadius: _controller.value * 2,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: widget.color.withValues(
                    alpha: 0.5 + (_controller.value * 0.5),
                  ),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: widget.color,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class EnterpriseAvatar extends StatelessWidget {
  const EnterpriseAvatar({
    super.key,
    required this.imageUrl,
    this.size = 32,
    this.name,
  });

  final String imageUrl;
  final double size;
  final String? name;

  @override
  Widget build(BuildContext context) {
    Widget avatar = ClipRRect(
      borderRadius: BorderRadius.circular(size / 2),
      child: Image.asset(
        imageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: const Color(0xff1D4ED8).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                name != null && name!.isNotEmpty ? name![0].toUpperCase() : '?',
                style: TextStyle(
                  fontSize: size * 0.4,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff1D4ED8),
                ),
              ),
            ),
          );
        },
      ),
    );

    if (name != null) {
      avatar = Tooltip(message: name!, child: avatar);
    }
    return avatar;
  }
}
