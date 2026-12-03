import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/property.dart';
import '../../widgets/common.dart';
import '../../l10n/l10n_ext.dart';

class PropertyCard extends StatelessWidget {
  const PropertyCard({
    super.key,
    required this.property,
    required this.onTap,
    required this.onFavorite,
  });

  final Property property;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final p = property;
    final l = context.l10n;
    final facts = <(IconData, String)>[
      if (p.landSize != null)
        (Icons.straighten_rounded, '${Fmt.number(p.landSize!)} ${l.landUnitShort(p.landUnit)}'),
      if (p.bedrooms != null) (Icons.bed_outlined, l.bedShort(p.bedrooms!)),
      if (p.bathrooms != null) (Icons.bathtub_outlined, l.bathShort(p.bathrooms!)),
      if (p.floorAreaSqft != null) (Icons.square_foot_rounded, l.sqftValue(Fmt.number(p.floorAreaSqft!))),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppColors.radius),
        border: Border.all(color: AppColors.bdr),
        boxShadow: AppColors.shadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    LocalImage(relativePath: p.coverPath, cacheWidth: 800),
                    Positioned(
                      left: 10,
                      top: 10,
                      child: Row(children: [
                        Pill(text: l.listing(p.listingType), bg: AppColors.gdk, fg: Colors.white),
                        const SizedBox(width: 6),
                        if (p.status != 'available') StatusBadge(p.status),
                      ]),
                    ),
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        child: IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: onFavorite,
                          icon: Icon(
                            p.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: p.isFavorite ? AppColors.danger : AppColors.soft,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            Fmt.priceShort(p.price, l) + l.priceSuffix(p.priceUnit),
                            style: const TextStyle(
                              color: AppColors.gold,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(l.type(p.propertyType),
                            style: const TextStyle(
                                color: AppColors.g, fontWeight: FontWeight.w600, fontSize: 12.5)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.txt),
                    ),
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.location_on_outlined, size: 16, color: AppColors.muted),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(l.locationLabel(p),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.soft, fontSize: 13)),
                      ),
                    ]),
                    if (facts.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      const Divider(),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 14,
                        runSpacing: 6,
                        children: [
                          for (final f in facts)
                            Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(f.$1, size: 16, color: AppColors.glt),
                              const SizedBox(width: 4),
                              Text(f.$2,
                                  style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.soft,
                                      fontWeight: FontWeight.w500)),
                            ]),
                        ],
                      ),
                    ],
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
