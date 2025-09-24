import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../models/bird.dart';
import '../widgets/bird_card.dart';

class BirdCarouselScreen extends StatefulWidget {
  const BirdCarouselScreen({Key? key}) : super(key: key);

  @override
  State<BirdCarouselScreen> createState() => _BirdCarouselScreenState();
}

class _BirdCarouselScreenState extends State<BirdCarouselScreen>
    with TickerProviderStateMixin {
  // Bird data
  late List<Bird> birds;
  late List<Bird> filteredBirds;

  // Carousel controller (use CarouselSliderController for carousel_slider v5+)
  final CarouselSliderController carouselController = CarouselSliderController();

  // Current page tracking
  int currentIndex = 0;

  // Search functionality
  bool isSearchActive = false;
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

  // Animation controllers
  late AnimationController _searchAnimationController;
  late Animation<double> _searchAnimation;

  // Page controller for smooth transitions
  bool isAutoPlay = false;

  @override
  void initState() {
    super.initState();

    // Initialize bird data
    birds = getBirds();
    filteredBirds = List.from(birds);

    // Initialize search animation
    _searchAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _searchAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _searchAnimationController,
      curve: Curves.easeInOut,
    ));

    // Listen to search text changes
    searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchAnimationController.dispose();
    searchController.dispose();
    searchFocusNode.dispose();
    super.dispose();
  }

  // Search functionality
  void _onSearchChanged() {
    final query = searchController.text;
    setState(() {
      filteredBirds = searchBirds(query);
      currentIndex = 0; // Reset to first result
    });

    if (filteredBirds.isNotEmpty) {
      // animateToPage is the correct API in v5+
      carouselController.animateToPage(
        0,
        duration: const Duration(milliseconds: 800),
        curve: Curves.linear,
      );
    }
  }

  void _toggleSearch() {
    setState(() {
      isSearchActive = !isSearchActive;
    });

    if (isSearchActive) {
      _searchAnimationController.forward();
      Future.delayed(const Duration(milliseconds: 300), () {
        searchFocusNode.requestFocus();
      });
    } else {
      _searchAnimationController.reverse();
      searchController.clear();
      searchFocusNode.unfocus();
      setState(() {
        filteredBirds = List.from(birds);
        currentIndex = 0;
      });
    }
  }

  // Toggle favorite status
  void _toggleFavorite() {
    if (filteredBirds.isNotEmpty && currentIndex < filteredBirds.length) {
      setState(() {
        filteredBirds[currentIndex].isFavorite =
            !filteredBirds[currentIndex].isFavorite;
      });

      // Show feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            filteredBirds[currentIndex].isFavorite
                ? 'Added to favorites'
                : 'Removed from favorites',
          ),
          duration: const Duration(seconds: 1),
          backgroundColor: filteredBirds[currentIndex].isFavorite
              ? Colors.green
              : Colors.grey,
        ),
      );

      // Haptic feedback
      HapticFeedback.lightImpact();
    }
  }

  // Share bird information
  void _shareBird() {
    if (filteredBirds.isNotEmpty && currentIndex < filteredBirds.length) {
      final bird = filteredBirds[currentIndex];
      // In a real app, you would use share_plus package
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sharing ${bird.name} (${bird.teluguName})'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  // Auto-play toggle
  void _toggleAutoPlay() {
    setState(() {
      isAutoPlay = !isAutoPlay;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isAutoPlay ? 'Auto-play enabled' : 'Auto-play disabled'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // Main carousel
          if (filteredBirds.isNotEmpty)
            CarouselSlider.builder(
              carouselController: carouselController,
              itemCount: filteredBirds.length,
              itemBuilder: (context, index, realIndex) {
                return BirdCard(
                  bird: filteredBirds[index],
                  onFavoriteToggle: _toggleFavorite,
                );
              },
              options: CarouselOptions(
                height: screenSize.height,
                viewportFraction: 1.0,
                enableInfiniteScroll: filteredBirds.length > 1,
                autoPlay: isAutoPlay,
                autoPlayInterval: const Duration(seconds: 4),
                autoPlayAnimationDuration: const Duration(milliseconds: 800),
                autoPlayCurve: Curves.easeInOut,
                enlargeCenterPage: false,
                scrollDirection: Axis.horizontal,
                onPageChanged: (index, reason) {
                  setState(() {
                    currentIndex = index;
                  });
                  // Haptic feedback on page change
                  HapticFeedback.selectionClick();
                },
              ),
            )
          else
            // No results found
            Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.black,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search_off,
                      size: 80,
                      color: Colors.white54,
                    ),
                    SizedBox(height: 20),
                    Text(
                      'No birds found',
                      style: TextStyle(
                        fontSize: 24,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Try a different search term',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Top overlay with search and navigation
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.8),
                    Colors.black.withOpacity(0.4),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.7, 1.0],
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // App title and controls
                      Row(
                        children: [
                          // App title
                          if (!isSearchActive)
                            const Expanded(
                              child: Text(
                                'Birds of India',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      blurRadius: 8.0,
                                      color: Colors.black,
                                      offset: Offset(1.0, 1.0),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          // Search bar (animated)
                          AnimatedBuilder(
                            animation: _searchAnimation,
                            builder: (context, child) {
                              return SizeTransition(
                                sizeFactor: _searchAnimation,
                                axis: Axis.horizontal,
                                child: Container(
                                  width: screenSize.width * 0.6,
                                  height: 45,
                                  margin: const EdgeInsets.only(right: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.9),
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  child: TextField(
                                    controller: searchController,
                                    focusNode: searchFocusNode,
                                    decoration: const InputDecoration(
                                      hintText: 'Search birds...',
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 12,
                                      ),
                                      prefixIcon: Icon(Icons.search),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),

                          // Action buttons
                          Row(
                            children: [
                              // Search toggle
                              Container(
                                decoration: BoxDecoration(
                                  color: isSearchActive
                                      ? Colors.blue.withOpacity(0.8)
                                      : Colors.black.withOpacity(0.5),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: IconButton(
                                  onPressed: _toggleSearch,
                                  icon: Icon(
                                    isSearchActive ? Icons.close : Icons.search,
                                    color: Colors.white,
                                  ),
                                  tooltip:
                                      isSearchActive ? 'Close search' : 'Search birds',
                                ),
                              ),

                              const SizedBox(width: 8),

                              // Auto-play toggle
                              Container(
                                decoration: BoxDecoration(
                                  color: isAutoPlay
                                      ? Colors.green.withOpacity(0.8)
                                      : Colors.black.withOpacity(0.5),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: IconButton(
                                  onPressed: _toggleAutoPlay,
                                  icon: Icon(
                                    isAutoPlay ? Icons.pause : Icons.play_arrow,
                                    color: Colors.white,
                                  ),
                                  tooltip:
                                      isAutoPlay ? 'Stop auto-play' : 'Start auto-play',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Page indicators
                      if (filteredBirds.isNotEmpty)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Counter text
                            Text(
                              '${currentIndex + 1} of ${filteredBirds.length}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),

                            const SizedBox(width: 16),

                            // Dot indicators (limited to 5 for space)
                            ...List.generate(
                              filteredBirds.length > 5 ? 5 : filteredBirds.length,
                              (index) {
                                final actualIndex = filteredBirds.length > 5
                                    ? (currentIndex < 3 ? index : currentIndex - 2 + index)
                                    : index;

                                return GestureDetector(
                                  onTap: () => carouselController.animateToPage(
                                    actualIndex,
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                  ),
                                  child: Container(
                                    width: currentIndex == actualIndex ? 12.0 : 8.0,
                                    height: currentIndex == actualIndex ? 12.0 : 8.0,
                                    margin: const EdgeInsets.symmetric(horizontal: 3.0),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: currentIndex == actualIndex
                                          ? Colors.white
                                          : Colors.white.withOpacity(0.5),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.3),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Navigation arrows (only show if more than one bird)
          if (filteredBirds.length > 1) ...[
            // Left arrow
            Positioned(
              left: 20,
              top: screenSize.height * 0.5 - 30,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: IconButton(
                  onPressed: () {
                    carouselController.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
                    size: 24,
                  ),
                  tooltip: 'Previous bird',
                ),
              ),
            ),

            // Right arrow
            Positioned(
              right: 20,
              top: screenSize.height * 0.5 - 30,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: IconButton(
                  onPressed: () {
                    carouselController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  icon: const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white,
                    size: 24,
                  ),
                  tooltip: 'Next bird',
                ),
              ),
            ),
          ],

          // Bottom action bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.8),
                    Colors.transparent,
                  ],
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Favorite button
                      if (filteredBirds.isNotEmpty)
                        Container(
                          decoration: BoxDecoration(
                            color: filteredBirds[currentIndex].isFavorite
                                ? Colors.red.withOpacity(0.9)
                                : Colors.black.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: IconButton(
                            onPressed: _toggleFavorite,
                            icon: Icon(
                              filteredBirds[currentIndex].isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: Colors.white,
                              size: 28,
                            ),
                            tooltip: 'Add to favorites',
                          ),
                        ),

                      // Share button
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: IconButton(
                          onPressed: _shareBird,
                          icon: const Icon(
                            Icons.share,
                            color: Colors.white,
                            size: 28,
                          ),
                          tooltip: 'Share bird',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
