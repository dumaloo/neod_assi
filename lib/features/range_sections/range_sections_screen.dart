import 'package:flutter/material.dart';
import 'package:neod_assi/data/range_repository.dart';
import 'package:neod_assi/features/range_sections/range_sections_viewmodel.dart';
import 'package:neod_assi/features/range_sections/widgets/vertical_range_bar.dart';

class RangeSectionsScreen extends StatefulWidget {
  const RangeSectionsScreen({super.key});

  @override
  State<RangeSectionsScreen> createState() => _RangeSectionsScreenState();
}

class _RangeSectionsScreenState extends State<RangeSectionsScreen> {
  late final RangeSectionsViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = RangeSectionsViewModel(RangeRepository());
    viewModel.loadRangeSections();
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, _) {
        if (viewModel.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (viewModel.error != null) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Error: ${viewModel.error!.message}"),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: viewModel.loadRangeSections,
                    child: const Text("Retry"),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text("Range Sections"),
            actions: [
              // Retry
              IconButton(
                  onPressed: viewModel.loadRangeSections,
                  icon: const Icon(Icons.refresh))
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Enter value",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: viewModel.updateInput,
                ),
                const SizedBox(height: 20),
                // Vertical bar only
                Expanded(
                  child: Center(
                    child: Container(
                      color: Colors.grey[200],
                      width: 500,
                      child: VerticalRangeBar(
                        sections: viewModel.sections,
                        value: viewModel.inputValue,
                      ),
                    ),
                  ),
                ),

                SizedBox(
                  height: 20,
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
