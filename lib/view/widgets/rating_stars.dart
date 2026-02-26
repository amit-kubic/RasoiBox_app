import 'package:flutter/material.dart';

class RatingStars extends StatelessWidget {
  final double rating;

  const RatingStars({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {
    int fullStars = rating.floor();
    bool halfStar = (rating - fullStars) >= 0.5;

    return Row(
      children: [
        ...List.generate(
            fullStars,
            (index) => const Icon(
                  Icons.star,
                  color: Colors.orange,
                )),
        if (halfStar)
          const Icon(Icons.star_half,
              color: Colors.orange),
        Text(" ($rating)")
      ],
    );
  }
}