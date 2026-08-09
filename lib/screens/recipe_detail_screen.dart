import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/recipe.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import 'shopping_list_screen.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final List<bool> _completedSteps = [];

  @override
  void initState() {
    super.initState();
    _completedSteps.addAll(List.generate(widget.recipe.steps.length, (index) => false));
  }

  void _startSamsungFoodStepByStepCooking(BuildContext context) {
    int currentStep = 0;
    final recipe = widget.recipe;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final isLastStep = currentStep == recipe.steps.length - 1;
            return Container(
              height: MediaQuery.of(context).size.height * 0.72,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Header & Step Indicator (Samsung Food Style)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Mode Memasak Samsung Food 👨‍🍳',
                              style: TextStyle(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              recipe.title,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: (currentStep + 1) / recipe.steps.length,
                    backgroundColor: Colors.orange.shade50,
                    color: AppColors.primary,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Langkah ${currentStep + 1} dari ${recipe.steps.length}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  // Large Step Instruction Card
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: const BoxDecoration(
                                color: AppColors.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${currentStep + 1}',
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              recipe.steps[currentStep],
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                height: 1.5,
                                color: AppColors.onBackground,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Bottom Stepper Action Buttons
                  Row(
                    children: [
                      if (currentStep > 0)
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              setModalState(() => currentStep--);
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            icon: const Icon(Icons.arrow_back_rounded, size: 16),
                            label: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Sebelumnya'),
                            ),
                          ),
                        ),
                      if (currentStep > 0) const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            if (isLastStep) {
                              // Deduct used ingredients from inventory & close modal
                              final provider = Provider.of<AppProvider>(context, listen: false);
                              provider.deductRecipeIngredientsFromInventory(recipe);

                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('🎉 Masakan Selesai! Stok bahan yang digunakan otomatis berkurang dari Kulkas!'),
                                  backgroundColor: AppColors.primary,
                                  duration: Duration(seconds: 4),
                                ),
                              );
                            } else {
                              setModalState(() => currentStep++);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isLastStep ? AppColors.fresh : AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          icon: Icon(isLastStep ? Icons.check_circle_rounded : Icons.arrow_forward_rounded, size: 16, color: Colors.white),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              isLastStep ? 'Selesai Memasak! 🎉' : 'Langkah Berikutnya ➡️',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    final missingIngs = recipe.missingIngredients;
    final provider = Provider.of<AppProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Hero Image Header App Bar
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                recipe.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  shadows: [Shadow(color: Colors.black87, blurRadius: 8)],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    recipe.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey.shade400),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.black.withValues(alpha: 0.6), Colors.transparent, Colors.black.withValues(alpha: 0.8)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                child: CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: IconButton(
                    icon: Icon(
                      provider.isRecipeSaved(recipe.id) ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                      color: provider.isRecipeSaved(recipe.id) ? AppColors.primary : Colors.white,
                    ),
                    onPressed: () {
                      final isSavedNow = !provider.isRecipeSaved(recipe.id);
                      provider.toggleSaveRecipe(recipe.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isSavedNow
                                ? '📌 Resep "${recipe.title}" disimpan ke Favorit!'
                                : 'Resep "${recipe.title}" dihapus dari Favorit',
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8.0, bottom: 8.0, right: 12.0),
                child: CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: IconButton(
                    icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ShoppingListScreen()),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Match Percentage & Cooking Quick Info Grid (Modern Stat Tiles)
                  Row(
                    children: [
                      Expanded(
                        child: _buildModernStatTile(
                          icon: Icons.timer_rounded,
                          iconColor: const Color(0xFFFF9D4D),
                          bgColor: const Color(0xFFFFF4EB),
                          value: '${recipe.cookTimeMinutes} mnt',
                          label: 'Waktu',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildModernStatTile(
                          icon: Icons.bar_chart_rounded,
                          iconColor: const Color(0xFF3B82F6),
                          bgColor: const Color(0xFFEFF6FF),
                          value: recipe.difficulty,
                          label: 'Tingkat',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildModernStatTile(
                          icon: Icons.local_fire_department_rounded,
                          iconColor: const Color(0xFFEF4444),
                          bgColor: const Color(0xFFFEF2F2),
                          value: '${recipe.calories} kcal',
                          label: 'Kalori',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildModernStatTile(
                          icon: Icons.auto_awesome_rounded,
                          iconColor: const Color(0xFF10B981),
                          bgColor: const Color(0xFFECFDF5),
                          value: '${recipe.matchPercentage}%',
                          label: 'Cocok',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Missing Ingredients Warning Banner if not 100%
                  if (missingIngs.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.orange.shade300),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.shopping_bag_outlined, color: Colors.orange, size: 22),
                              const SizedBox(width: 8),
                              Text(
                                '${missingIngs.length} Bahan Belum Ada di Kulkas',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.deepOrange),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Bahan kurang: ${missingIngs.map((e) => "${e.name} (${e.amount})").join(", ")}',
                            style: const TextStyle(fontSize: 12, color: Colors.black87),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                provider.addMissingIngredientsToShopping(missingIngs);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('${missingIngs.length} bahan kurang telah ditambahkan ke Catatan Belanja! 🛒'),
                                    action: SnackBarAction(
                                      label: 'LIHAT DAFTAR',
                                      textColor: Colors.amber,
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (_) => const ShoppingListScreen()),
                                        );
                                      },
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepOrange,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                              label: Text(
                                'Tambah ${missingIngs.length} Bahan Kurang ke Catatan Belanja',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Ingredients Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Bahan-bahan Resep',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${recipe.availableIngredients.length}/${recipe.ingredients.length} Tersedia',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: recipe.matchPercentage == 100 ? AppColors.fresh : Colors.orange.shade800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: recipe.ingredients.map((ing) {
                        return ListTile(
                          leading: Icon(
                            ing.isAvailableInInventory ? Icons.check_circle_rounded : Icons.add_shopping_cart_rounded,
                            color: ing.isAvailableInInventory ? AppColors.fresh : Colors.deepOrange,
                          ),
                          title: Text(
                            ing.name,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: ing.isAvailableInInventory ? AppColors.onBackground : Colors.deepOrange.shade900,
                            ),
                          ),
                          subtitle: Text(
                            ing.isAvailableInInventory ? 'Tersedia di Kulkas/Pantry' : 'Belum Ada (Perlu Beli)',
                            style: TextStyle(
                              fontSize: 11,
                              color: ing.isAvailableInInventory ? Colors.green : Colors.deepOrange,
                            ),
                          ),
                          trailing: Text(
                            ing.amount,
                            style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Cooking Steps Section
                  const Text(
                    'Langkah Memasak',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: recipe.steps.length,
                    itemBuilder: (context, index) {
                      final isDone = _completedSteps[index];
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _completedSteps[index] = !_completedSteps[index];
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isDone ? Colors.green.shade50 : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDone ? AppColors.fresh : Colors.grey.shade200,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: isDone ? AppColors.fresh : AppColors.primaryContainer,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: isDone
                                      ? const Icon(Icons.check, color: Colors.white, size: 18)
                                      : Text(
                                          '${index + 1}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.onPrimaryContainer,
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  recipe.steps[index],
                                  style: TextStyle(
                                    fontSize: 14,
                                    height: 1.4,
                                    color: isDone ? Colors.grey.shade700 : AppColors.onBackground,
                                    decoration: isDone ? TextDecoration.lineThrough : null,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  // Finish Button & Samsung Food Stepper Mode Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _startSamsungFoodStepByStepCooking(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.restaurant_menu_rounded, color: Colors.white, size: 20),
                      label: const Text(
                        'Mulai Memasak Step-by-Step 👨‍🍳',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernStatTile({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: bgColor, width: 1.5),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: AppColors.onBackground,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
