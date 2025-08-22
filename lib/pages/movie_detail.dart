import 'dart:io';
import 'package:flutter/material.dart';

class MovieDetailScreen extends StatelessWidget {
  final Map movie;

  const MovieDetailScreen({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(15, 29, 56, 1),
      appBar: AppBar(
        title: Text(movie['title'] ?? "Movie"),
        backgroundColor: const Color.fromRGBO(15, 29, 56, 1),
        elevation: 0,
      ),
      body: ListView(
        children: [
          // Poster Banner
          if (movie['poster'] != null)
            Container(
              height: 250,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: FileImage(File(movie['poster'])),
                  fit: BoxFit.cover,
                ),
              ),
            )
          else
            Container(
              height: 250,
              color: Colors.grey,
              child: const Center(
                child: Icon(Icons.movie, size: 80, color: Colors.white70),
              ),
            ),

          // Movie Info
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  movie['title'] ?? "Untitled",
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),

                // Rating
                Row(
                  children: [
                    for (int i = 1; i <= 5; i++)
                      Icon(
                        i <= (movie['rating'] ?? 0).round()
                            ? Icons.star
                            : Icons.star_border,
                        color: Colors.amber,
                      ),
                    const SizedBox(width: 8),
                    Text(
                      "${movie['rating']?.toStringAsFixed(1) ?? "0.0"} / 5",
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Library
                Text(
                  "Category: ${movie['library'] ?? "Uncategorized"}",
                  style: const TextStyle(
                      color: Colors.white70, fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 16),

                // Description
                Text(
                  movie['description'] ?? "No description available.",
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
