import 'package:flutter/material.dart';
import '../core/theme.dart';

class LocationAutocomplete extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final Function(String, double, double) onSelected;
  final List<Map<String, dynamic>> locations;

  const LocationAutocomplete({
    super.key,
    required this.controller,
    required this.labelText,
    required this.onSelected,
    required this.locations,
  });

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<Map<String, dynamic>>(
      textEditingController: controller,
      focusNode: FocusNode(),
      displayStringForOption: (option) => option['name'],
      optionsBuilder: (TextEditingValue textEditingValue) {
        if (textEditingValue.text.isEmpty) {
          return const Iterable<Map<String, dynamic>>.empty();
        }
        return locations.where((loc) {
          return loc['name'].toString().toLowerCase().contains(
            textEditingValue.text.toLowerCase(),
          );
        });
      },
      onSelected: (Map<String, dynamic> selection) {
        onSelected(selection['name'], selection['lat'], selection['lng']);
      },
      fieldViewBuilder:
          (
            BuildContext context,
            TextEditingController textEditingController,
            FocusNode focusNode,
            VoidCallback onFieldSubmitted,
          ) {
            return TextFormField(
              controller: textEditingController,
              focusNode: focusNode,
              onFieldSubmitted: (String value) {
                onFieldSubmitted();
              },
              decoration: InputDecoration(
                labelText: labelText,
                prefixIcon: const Icon(
                  Icons.location_on,
                  color: AppTheme.primaryColor,
                ),
                suffixIcon: const Icon(Icons.search),
              ),
            );
          },
      optionsViewBuilder:
          (
            BuildContext context,
            AutocompleteOnSelected<Map<String, dynamic>> onSelected,
            Iterable<Map<String, dynamic>> options,
          ) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 4.0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: 200,
                    maxWidth:
                        MediaQuery.of(context).size.width - 32, // Minus padding
                  ),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (BuildContext context, int index) {
                      final Map<String, dynamic> option = options.elementAt(
                        index,
                      );
                      return ListTile(
                        leading: const Icon(
                          Icons.location_on,
                          color: AppTheme.hintColor,
                        ),
                        title: Text(option['name']),
                        onTap: () {
                          onSelected(option);
                        },
                      );
                    },
                  ),
                ),
              ),
            );
          },
    );
  }
}
