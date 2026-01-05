import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_html/flutter_html.dart';

import '../../core/providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Podcasts')),
      body: categoriesAsync.when(
        data: (categories) {
          return ListView.builder(
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      category.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  SizedBox(
                    height: 260, // ✅ un peu plus haut pour la description HTML
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: category.podcasts.length,
                      itemBuilder: (context, i) {
                        final podcast = category.podcasts[i];

                        return SizedBox(
                          width: 180,
                          child: GestureDetector(
                            onTap: () {
                              context.push('/podcast', extra: podcast);
                            },
                            child: Card(
                              margin: const EdgeInsets.symmetric(horizontal: 8),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Image.network(
                                    podcast.imageUrl,
                                    height: 120,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                                    child: Text(
                                      podcast.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.titleSmall,
                                    ),
                                  ),

                                  // ✅ Description HTML (petit aperçu)
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
                                    child: SizedBox(
                                      height: 70,
                                      child: DefaultTextStyle.merge(
                                        style: Theme.of(context).textTheme.bodySmall,
                                        child: Html(
                                          data: podcast.description,
                                          style: {
                                            "body": Style(
                                              margin: Margins.zero,
                                              padding: HtmlPaddings.zero,
                                              maxLines: 3,
                                              textOverflow: TextOverflow.ellipsis,
                                            ),
                                            "p": Style(
                                              margin: Margins.zero,
                                              padding: HtmlPaddings.zero,
                                              maxLines: 3,
                                              textOverflow: TextOverflow.ellipsis,
                                            ),
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
      ),
    );
  }
}
