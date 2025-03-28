import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubits/search_cubit/search_cubit.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/components/components.dart';
import '../product_screen/product_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kMainColor,
        title: Text(AppLocalizations.of(context).translate("search_what_you_want")),
        leading: IconButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.arrow_back_ios)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: TextFormField(
              controller: _searchController,
              onChanged: (value) {
                context.read<SearchCubit>().searchProducts(value);
              },
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                labelText: AppLocalizations.of(context).translate("search..."),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                ),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<SearchCubit, SearchState>(
              builder: (context, state) {
                if (state is SearchLoading) {
                  return const Center(child: CupertinoActivityIndicator());
                } else if (state is SearchError) {
                  return Center(child: Text(state.message));
                } else if (state is SearchSuccess) {
                  final results = state.searchResults;
                  if (results.isEmpty) {
                    return const Center(child: Text('No results found'));
                  } else {
                    return ListView.builder(
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final product = results[index];
                        return GestureDetector(
                          onTap: () {
                            navigateTo(
                                context,
                                ProductScreen(
                                    serviceID: product.id.toString()));
                          },
                          child: ListTile(
                            title: Text(
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                                product.titleAr ?? 'No Title'),
                            subtitle: Text(
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w400),
                                product.titleEn ?? 'No Title'),

                            leading: product.photo != null && product.photo!.isNotEmpty
                                ? CachedNetworkImage(
                              imageUrl: product.photo!,
                              errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                              placeholder: (context, url) =>
                              const CupertinoActivityIndicator(),
                            )
                                : const SizedBox(),
                          ),
                        );
                      },
                    );
                  }
                }
                return  Center(child: Text(AppLocalizations.of(context).translate("start_search")));
              },
            ),
          ),
        ],
      ),
    );
  }
}
