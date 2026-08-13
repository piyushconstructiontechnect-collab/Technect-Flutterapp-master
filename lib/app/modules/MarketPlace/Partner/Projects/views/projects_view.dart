import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:construction_technect/app/core/widgets/location_screen.dart';
import 'package:construction_technect/app/modules/CRM/bottom/views/bottom_view.dart';
import 'package:construction_technect/app/modules/MarketPlace/Connector/ProjectDetails/models/connector_Project_model.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/Projects/controllers/projects_controller.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/switchAccount/show_switch_account_bottomsheet.dart';
import 'package:construction_technect/app/modules/MarketPlace/Partner/switchAccount/switch_account_controller.dart';
import 'package:shimmer/shimmer.dart';

class ProjectsView extends StatefulWidget {
  const ProjectsView({super.key});

  @override
  State<ProjectsView> createState() => _ProjectsViewState();
}

class _ProjectsViewState extends State<ProjectsView> {
  final ProjectsController controller = Get.find<ProjectsController>();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    // Trigger loadMore when user is within 200px of the bottom
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      controller.loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // if (categoryData.isNotEmpty &&
      //     selectedIndexFromPrev < categoryData.length) {
      //   controller.loadSubCategory(
      //     categoryId: categoryData[selectedIndexFromPrev].id ?? "",
      //     index: selectedIndexFromPrev,
      //     categoryName: categoryData[selectedIndexFromPrev].name ?? "",
      //   );
      // }
      final locationController = Get.put(LocationController());

      /// 2️⃣ Fetch address API (this will also open the bottom sheet if addresses exist)
      await locationController.fetchAddresses();

      /// 3️⃣ If no addresses, ensure the bottom sheet is still opened to allow adding one
      if (locationController.userAddresses.isEmpty) {
        locationController.openLocationBottomSheet();
      }
    });
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return Column(
          children: [
            _buildSearchAndFilter(),
            _buildMainCategoryRow(),
            Expanded(
              child: Obx(
                () => Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (controller.projectTypes.isNotEmpty) _buildSubTypeColumnSelector(),
                    Expanded(child: _buildProjectsList()),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
      bottomNavigationBar: const ProjectsBottomNavBar(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black),
        onPressed: () {
          // Get.back();
          Navigator.pop(context);
        },
      ),
      title: Text("Projects", style: MyTexts.medium20.copyWith(color: Colors.black)),
      // actions: [
      //   IconButton(
      //     icon: const Icon(Icons.more_vert, color: Colors.black),
      //     onPressed: () {},
      //   ),
      // ],
    );
  }

  Widget _buildSearchAndFilter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              // 1. Search Bar
              Expanded(
                flex: 4,
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.search, color: Colors.grey, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: controller.searchTextController,
                          decoration: const InputDecoration(
                            hintText: "Search for",
                            hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _showFilterBottomSheet(),
                        child: Icon(Icons.filter_alt, color: Colors.grey.shade400, size: 18),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // 2. Radius Button
              GestureDetector(
                onTap: () => _showRadiusPicker(),
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.map_outlined, size: 18, color: Colors.blueGrey.shade400),
                      const SizedBox(width: 4),
                      Obx(
                        () => Text(
                          controller.activeFilter.value.radiusInKm != null
                              ? "${controller.activeFilter.value.radiusInKm}km"
                              : "Radius",
                          style: const TextStyle(
                            color: Color(0xFF1B2F62),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // 3. View Toggle Button
              Obx(
                () => GestureDetector(
                  onTap: () => controller.isGridView.toggle(),
                  child: Container(
                    height: 48,
                    width: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Icon(
                      controller.isGridView.value
                          ? Icons.grid_view_rounded
                          : Icons.format_list_bulleted_rounded,
                      color: const Color.fromARGB(255, 253, 209, 86),
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildActiveFilterChips(),
        ],
      ),
    );
  }

  Widget _buildActiveFilterChips() {
    return Obx(() {
      final filter = controller.activeFilter.value;
      final chips = <Widget>[];

      if (filter.status != null && filter.status!.isNotEmpty) {
        chips.add(_buildChip(filter.status!, () => controller.updateFilter(status: '')));
      }

      if (filter.radiusInKm != null) {
        chips.add(
          _buildChip("${filter.radiusInKm}km", () => controller.updateFilter()),
        );
      }

      if (filter.sortBy != null && filter.sortBy!.isNotEmpty) {
        chips.add(_buildChip("Sorted", () => controller.updateFilter(sortBy: '')));
      }

      if (chips.isEmpty) return const SizedBox.shrink();

      return SizedBox(
        height: 32,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            ...chips,
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => controller.clearFilters(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Center(
                  child: Text(
                    "Clear all",
                    style: TextStyle(
                      color: Colors.red.shade400,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildChip(String label, VoidCallback onRemove) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2F62).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1B2F62).withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF1B2F62),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close, size: 14, color: Color(0xFF1B2F62)),
          ),
        ],
      ),
    );
  }

  // Main categories (Projects, Merchant, etc.) displayed in horizontal row at top
  Widget _buildMainCategoryRow() {
    return Container(
      height: 100,
      color: Colors.white,
      child: Obx(
        () => ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: controller.mainCategories.length,
          itemBuilder: (context, index) {
            final category = controller.mainCategories[index];
            return Obx(() {
              final isSelected = controller.selectedCategory.value == index;
              return ClipRect(
                child: InkWell(
                  onTap: () {
                    controller.onCategorySelected(index);
                  },
                  child: AnimatedScale(
                    scale: isSelected ? 1.1 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: Container(
                      width: 105,
                      height: 95,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        image: isSelected
                            ? const DecorationImage(
                                image: AssetImage(Asset.activeCategoryBg),
                                fit: BoxFit.fitWidth,
                              )
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ClipOval(
                            child: CachedNetworkImage(
                              imageUrl:
                                  category.image?.url ??
                                  "https://d2gs70k7hsx3xo.cloudfront.net/placeholder.png",
                              width: 30,
                              height: 30,
                              fit: BoxFit.cover,

                              /// 🔥 SHIMMER PLACEHOLDER
                              placeholder: (context, url) => Shimmer.fromColors(
                                baseColor: Colors.grey.shade300,
                                highlightColor: Colors.grey.shade100,
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),

                              /// ❌ ERROR
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.category, color: MyColors.primary, size: 30),
                            ),
                          ),
                          const SizedBox(height: 2),
                          SizedBox(
                            width: 76,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 5),
                              child: Text(
                                category.name ?? "",
                                style: MyTexts.medium13.copyWith(
                                  color: isSelected ? Colors.black : Colors.grey.shade600,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                softWrap: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            });
          },
        ),
      ),
    );
  }

  // Sub-categories (Residential, Commercial, Industrial) displayed in vertical column on the left
  Widget _buildSubTypeColumnSelector() {
    return Container(
      width: 88,
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(right: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Obx(
        () => ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: controller.projectTypes.length,
          itemBuilder: (context, index) {
            final type = controller.projectTypes[index];
            return Obx(() {
              final isSelected = controller.selectedProjectType.value == index;
              return GestureDetector(
                onTap: () => controller.onProjectTypeSelected(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFE8EDF8) : Colors.transparent,
                    border: isSelected
                        ? const Border(left: BorderSide(color: Color(0xFF1B2F62), width: 3))
                        : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.grey.shade100,
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF1B2F62).withValues(alpha: 0.25),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ]
                              : null,
                        ),
                        child: ClipOval(
                          child: type.image?.url != null
                              ? CachedNetworkImage(
                                  imageUrl: type.image!.url!,
                                  width: 26,
                                  height: 26,
                                  fit: BoxFit.scaleDown,
                                  placeholder: (context, url) => Icon(
                                    Icons.category,
                                    size: 22,
                                    color: isSelected ? Colors.white : Colors.grey,
                                  ),
                                  errorWidget: (context, url, error) => Icon(
                                    Icons.business,
                                    size: 22,
                                    color: isSelected ? Colors.white : Colors.grey,
                                  ),
                                )
                              : Icon(
                                  Icons.business,
                                  size: 26,
                                  color: isSelected ? Colors.white : Colors.grey,
                                ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        type.name ?? "",
                        textAlign: TextAlign.center,
                        style: MyTexts.medium13.copyWith(
                          color: isSelected ? const Color(0xFF1B2F62) : Colors.grey.shade600,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),

                  // Text(
                  //   type.name ?? "",
                  //   textAlign: TextAlign.center,
                  //   style: MyTexts.medium12.copyWith(
                  //     color: isSelected ? const Color(0xFF1B2F62) : Colors.grey.shade600,
                  //     fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  //   ),
                  // ),
                ),
              );
            });
          },
        ),
      ),
    );
  }

  Widget _buildProjectsList() {
    return Obx(() {
      if (controller.isProjectsLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final projectsData = controller.projects;
      if (projectsData.isEmpty) {
        return const Center(
          child: Text("No data found", style: TextStyle(color: Colors.grey, fontSize: 14)),
        );
      }

      if (controller.isGridView.value) {
        return _buildProjectsGrid(projectsData);
      } else {
        return _buildProjectsVerticalList(projectsData);
      }
    });
  }

  Widget _buildProjectsVerticalList(List<ConnectorProject> data) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      // +1 for the footer item (loading spinner or end-of-list marker)
      itemCount: data.length + 1,
      itemBuilder: (context, index) {
        if (index == data.length) {
          return _buildPaginationFooter();
        }
        return _buildProjectCard(data[index]);
      },
    );
  }

  Widget _buildProjectsGrid(List<ConnectorProject> data) {
    return ListView.builder(
      controller: _scrollController,
      itemCount: 2, // [0] = grid, [1] = footer
      itemBuilder: (context, index) {
        if (index == 1) return _buildPaginationFooter();
        return GridView.builder(
          padding: const EdgeInsets.all(8),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 210,
          ),
          itemCount: data.length,
          itemBuilder: (context, i) => _buildProjectGridItem(data[i]),
        );
      },
    );
  }

  Widget _buildPaginationFooter() {
    return Obx(() {
      if (controller.isLoadingMore.value) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      }
      if (!controller.hasMoreData.value && controller.projects.isNotEmpty) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Center(
            child: Text(
              "— You've reached the end —",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        );
      }
      return const SizedBox.shrink();
    });
  }

  Widget _buildProjectGridItem(ConnectorProject project) {
    final imageUrl = project.images.isNotEmpty ? project.images[0].url : "";
    return InkWell(
      onTap: () => Get.toNamed(Routes.PROJECT_DETAIL, arguments: {'id': project.id}),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFAFAFA),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.withOpacity(0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                child: Text(
                  project.name,
                  style: MyTexts.medium14.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Image — fixed height
              SizedBox(
                height: 70,
                width: double.infinity,
                child: imageUrl.startsWith('http')
                    ? CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                        errorWidget: (context, url, error) =>
                            Image.asset(Asset.explore, fit: BoxFit.cover),
                      )
                    : Image.asset(Asset.explore, fit: BoxFit.cover),
              ),
              // Details — takes all remaining space, no overflow
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Name + address
                      Row(
                        children: [
                          const CircleAvatar(radius: 8, backgroundImage: AssetImage(Asset.profil)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  project.connectorProfile?.displayName ?? project.name,
                                  style: MyTexts.medium14.copyWith(
                                    color: Colors.black87,
                                    fontSize: 11,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  project.connectorProfile?.verificationDetails?.address ??
                                      project.displayAddress,
                                  style: MyTexts.regular12.copyWith(
                                    color: const Color(0xFF1B2F62).withOpacity(0.6),
                                    fontSize: 9,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 1, color: Color.fromARGB(255, 205, 205, 205)),
                      // Area row
                      Row(
                        children: [
                          Icon(Icons.grid_view_outlined, size: 12, color: Colors.grey.shade400),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              project.area,
                              style: MyTexts.medium12.copyWith(
                                color: Colors.black87,
                                fontWeight: FontWeight.bold,
                                fontSize: 9,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      // Connect button
                      GestureDetector(
                        onTap: () {
                          if (Get.find<CommonController>().checkGuestAndRedirect(context)) return;
                          controller.showConnectConfirmationDialog(project, context);
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: const Color(0xFF1B2F62),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'Connect',
                              style: MyTexts.medium12.copyWith(
                                color: const Color(0xFF1B2F62),
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProjectCard(ConnectorProject project) {
    final imageUrl = project.images.isNotEmpty ? project.images[0].url : "";
    return InkWell(
      onTap: () => Get.toNamed(Routes.PROJECT_DETAIL, arguments: {'id': project.id}),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.withOpacity(0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              project.name,
              style: MyTexts.medium14.copyWith(color: Colors.black, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    width: 80,
                    height: 65,
                    fit: BoxFit.cover,

                    /// 🔥 SHIMMER PLACEHOLDER
                    placeholder: (context, url) => Shimmer.fromColors(
                      baseColor: Colors.grey.shade300,
                      highlightColor: Colors.grey.shade100,
                      child: Container(
                        width: 80,
                        height: 65,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    /// ❌ ERROR
                    errorWidget: (context, url, error) =>
                        Image.asset(Asset.explore, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Row(
                    children: [
                      const CircleAvatar(radius: 14, backgroundImage: AssetImage(Asset.profil)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              project.connectorProfile?.displayName ?? "",
                              style: MyTexts.medium14.copyWith(color: Colors.black87),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              project.displayAddress,
                              style: MyTexts.regular12.copyWith(
                                color: const Color(0xFF1B2F62).withOpacity(0.6),
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Divider(height: 1, color: Color.fromARGB(255, 205, 205, 205)),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.grid_view_outlined, size: 16, color: Colors.grey.shade400),
                const SizedBox(width: 4),
                Text(
                  project.area,
                  style: MyTexts.medium12.copyWith(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                _buildConnectButton(project),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectButton(ConnectorProject project) {
    return Obx(() {
      const status = 'Connect';
      return GestureDetector(
        onTap: () {
          if (Get.find<CommonController>().checkGuestAndRedirect(context)) return;
          controller.showConnectConfirmationDialog(project, context);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFF1B2F62)),
          ),
          child: Text(
            status,
            style: MyTexts.medium12.copyWith(
              color: const Color(0xFF1B2F62),
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ),
      );
    });
  }

  void _showFilterBottomSheet() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        constraints: BoxConstraints(maxHeight: 80.h),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Filters", style: MyTexts.medium18.copyWith(color: Colors.black)),
                TextButton(
                  onPressed: () => controller.clearFilters(),
                  child: Text("Reset", style: TextStyle(color: Colors.red.shade400)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    Text("Project Status",
                        style: MyTexts.medium14.copyWith(color: Colors.grey.shade700)),
                    const SizedBox(height: 12),
                    Obx(
                      () => Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _StatusChip(
                            label: "Planning",
                            isSelected: controller.activeFilter.value.status == "Planning",
                            onTap: () => controller.updateFilter(status: "Planning"),
                          ),
                          _StatusChip(
                            label: "Ongoing",
                            isSelected: controller.activeFilter.value.status == "Ongoing",
                            onTap: () => controller.updateFilter(status: "Ongoing"),
                          ),
                          _StatusChip(
                            label: "Completed",
                            isSelected: controller.activeFilter.value.status == "Completed",
                            onTap: () => controller.updateFilter(status: "Completed"),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text("Sort By", style: MyTexts.medium14.copyWith(color: Colors.grey.shade700)),
                    const SizedBox(height: 12),
                    Obx(
                      () => Column(
                        children: [
                          _SortOption(
                            label: "Relevance",
                            isSelected: controller.activeFilter.value.sortBy == "relevance" ||
                                controller.activeFilter.value.sortBy == null,
                            onTap: () => controller.updateFilter(sortBy: "relevance"),
                          ),
                          _SortOption(
                            label: "Newest First",
                            isSelected: controller.activeFilter.value.sortBy == "newest",
                            onTap: () => controller.updateFilter(sortBy: "newest"),
                          ),
                          _SortOption(
                            label: "Area (High to Low)",
                            isSelected: controller.activeFilter.value.sortBy == "area_desc",
                            onTap: () => controller.updateFilter(sortBy: "area_desc"),
                          ),
                        ],
                      ),
                    ),
                    Obx(() {
                      if (controller.isDynamicFiltersLoading.value) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      if (controller.dynamicFilters.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 24),
                          Text("Specifications",
                              style: MyTexts.medium14.copyWith(color: Colors.grey.shade700)),
                          const SizedBox(height: 16),
                          ...controller.dynamicFilters.map((filter) {
                            final label = filter.filterLabel ?? filter.filterName ?? "";
                            final options = filter.filterOptions ?? [];
                            final key = filter.filterName ?? "";

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(label,
                                    style: MyTexts.medium12.copyWith(color: Colors.black87)),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: options.map((opt) {
                                    return Obx(() {
                                      final isSelected =
                                          controller.dynamicFilterValues[key] == opt;
                                      return ChoiceChip(
                                        label: Text(opt,
                                            style: TextStyle(
                                              color: isSelected ? Colors.white : Colors.black87,
                                              fontSize: 12,
                                            )),
                                        selected: isSelected,
                                        onSelected: (val) {
                                          controller.updateDynamicFilter(key, val ? opt : "");
                                        },
                                        selectedColor: const Color(0xFF1B2F62),
                                        backgroundColor: Colors.grey.shade100,
                                        checkmarkColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8)),
                                      );
                                    });
                                  }).toList(),
                                ),
                                const SizedBox(height: 20),
                              ],
                            );
                          }),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B2F62),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Get.back(),
                child: const Text("Apply Filters", style: TextStyle(color: Colors.white)),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showRadiusPicker() {
    final RxInt tempRadius = (controller.activeFilter.value.radiusInKm ?? 5).obs;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Search Radius", style: MyTexts.medium18.copyWith(color: Colors.black)),
            const SizedBox(height: 20),
            Obx(
              () => Column(
                children: [
                  Slider(
                    value: tempRadius.value.toDouble(),
                    min: 1,
                    max: 1000,
                    divisions: 99,
                    label: "${tempRadius.value} km",
                    activeColor: const Color(0xFF1B2F62),
                    onChanged: (val) {
                      tempRadius.value = val.toInt();
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("1 km", style: MyTexts.regular12),
                        Text(
                          "${tempRadius.value} km",
                          style: MyTexts.medium14.copyWith(color: const Color(0xFF1B2F62)),
                        ),
                        Text("1000 km", style: MyTexts.regular12),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B2F62),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  controller.updateFilter(radiusInKm: tempRadius.value);
                  Get.back();
                },
                child: const Text("Done", style: TextStyle(color: Colors.white)),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatusChip({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1B2F62) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? const Color(0xFF1B2F62) : Colors.grey.shade300),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade700,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _SortOption extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SortOption({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      title: Text(
        label,
        style: TextStyle(
          color: isSelected ? const Color(0xFF1B2F62) : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle, color: Color(0xFF1B2F62))
          : Icon(Icons.circle_outlined, color: Colors.grey.shade300),
    );
  }
}

class ProjectsBottomNavBar extends StatelessWidget {
  const ProjectsBottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    final CommonController commonController = Get.find<CommonController>();
    final isConnector = myPref.role.val == "connector";
    // const title = "Switch";
    final title = isConnector ? "Connector" : "Merchant";

    return Stack(
      alignment: Alignment.bottomCenter,
      clipBehavior: Clip.none,
      children: [
        CustomPaint(
          size: Size(100.w, 100),
          painter: BNBCustomPainter(),
          child: Container(
            height: 100,
            decoration: const BoxDecoration(
              // color: Colors.grey.,
            ),
            padding: const EdgeInsets.only(left: 10, right: 10, bottom: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: isConnector
                  ? [
                      _buildNavItem(
                        Asset.home,
                        Asset.home1,
                        "Home",
                        isSelected: false,
                        onTap: () => Navigator.pop(context),
                      ),
                      _buildNavItem(Asset.category, Asset.category1, "Category", isSelected: true),
                      const SizedBox(width: 40),
                      _buildNavItem(
                        Asset.shopping,
                        Asset.shopping1,
                        "Manage",
                        isSelected: false,
                        onTap: () {
                          if (Get.find<CommonController>().checkGuestAndRedirect(context)) return;
                          Get.toNamed(Routes.CONNECTOR_PROJECTS);
                        },
                      ),
                      // _buildNavItem(Asset.setting, Asset.setting, "Manage", isSelected: false),
                      _buildNavItem(
                        Asset.connection,
                        Asset.connection1,
                        "Connect",
                        isSelected: false,
                        onTap: () {
                          if (Get.find<CommonController>().checkGuestAndRedirect(context)) return;
                          Get.toNamed(Routes.CONNECTION_INBOX);
                        },
                      ),
                    ]
                  : [
                      _buildNavItem(
                        Asset.home,
                        Asset.home1,
                        "Home",
                        isSelected: false,
                        onTap: () => Get.back(),
                      ),
                      _buildNavItem(Asset.category, Asset.category1, "Category", isSelected: true),
                      const SizedBox(width: 40),
                      _buildNavItem(
                        Asset.setting,
                        Asset.setting,
                        "Manage",
                        isSelected: false,
                        onTap: () {
                          if (Get.find<CommonController>().checkGuestAndRedirect(context)) return;
                          Get.toNamed(Routes.INVENTORY);
                        },
                      ),
                      // _buildNavItem(Asset.setting, Asset.setting, "Manage", isSelected: false),
                      _buildNavItem(
                        Asset.connection,
                        Asset.connection1,
                        "Connect",
                        isSelected: false,
                        onTap: () {
                          if (Get.find<CommonController>().checkGuestAndRedirect(context)) return;
                          Get.toNamed(Routes.CONNECTION_INBOX);
                        },
                      ),
                    ],
            ),
          ),
        ),
        Positioned(
          bottom: 12,
          child: GestureDetector(
            onTap: () async {
              if (Get.find<CommonController>().checkGuestAndRedirect(context)) return;
              await commonController.fetchProfileDataM();
              Get.put<SwitchAccountController>(SwitchAccountController());
              showSwitchAccountBottomSheet(context);
            },
            child: Container(
              width: 65,
              height: 115,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF1B4F92), Color(0xFF1B2F62)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                // boxShadow: [
                //   BoxShadow(color: Colors.blue.withOpacity(0.3), spreadRadius: 4, blurRadius: 8),
                // ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.sync, color: Colors.white, size: 24),
                  Text(title, style: MyTexts.medium10.copyWith(color: Colors.white, fontSize: 8)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavItem(
    String icon,
    String icon2,
    String label, {
    required bool isSelected,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.translucent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            isSelected ? icon2 : icon,
            height: 24,
            width: 24,
            // colorFilter: ColorFilter.mode(
            //   isSelected ? const Color(0xFF1B2F62) : const Color(0xFF555555),
            //   BlendMode.srcIn,
            // ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: MyTexts.medium14.copyWith(
              color: isSelected ? const Color(0xFF1B2F62) : const Color(0xFF555555),
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

class ProjectsBNBPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = MyColors.tertiary
      ..style = PaintingStyle.fill;

    const double cornerRadius = 20.0;
    const double notchWidth = 60.0;
    const double topY = 15.0;

    final Path path = Path();
    path.moveTo(0, size.height);
    path.lineTo(0, topY + cornerRadius);
    path.quadraticBezierTo(0, topY, cornerRadius, topY); // Top-left rounded edge

    path.lineTo(size.width / 2 - notchWidth / 2 - 12, topY);

    // Smooth transition into the notch
    path.quadraticBezierTo(
      size.width / 2 - notchWidth / 2,
      topY,
      size.width / 2 - notchWidth / 2,
      topY + 8,
    );

    // The notch circle cutout
    path.arcToPoint(
      Offset(size.width / 2 + notchWidth / 2, topY + 8),
      radius: const Radius.circular(notchWidth / 2.2),
      clockwise: false,
    );

    // Smooth transition out of the notch
    path.quadraticBezierTo(
      size.width / 2 + notchWidth / 2,
      topY,
      size.width / 2 + notchWidth / 2 + 12,
      topY,
    );

    path.lineTo(size.width - cornerRadius, topY);
    path.quadraticBezierTo(
      size.width,
      topY,
      size.width,
      topY + cornerRadius,
    ); // Top-right rounded edge

    path.lineTo(size.width, size.height);

    // Bottom edge with center curve
    path.lineTo(size.width / 2 + notchWidth / 2 + 20, size.height);
    path.quadraticBezierTo(
      size.width / 2,
      size.height + 15,
      size.width / 2 - notchWidth / 2 - 20,
      size.height,
    );

    path.lineTo(0, size.height);
    path.close();

    canvas.drawShadow(path, Colors.black.withOpacity(0.5), 8, true);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false;
  }
}
