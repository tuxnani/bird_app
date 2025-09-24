import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/bird.dart';

class BirdCard extends StatefulWidget {
  final Bird bird;
  final VoidCallback? onFavoriteToggle;
  final bool showDetails;

  const BirdCard({
    Key? key, 
    required this.bird,
    this.onFavoriteToggle,
    this.showDetails = true,
  }) : super(key: key);

  @override
  State<BirdCard> createState() => _BirdCardState();
}

class _BirdCardState extends State<BirdCard> 
    with TickerProviderStateMixin {
  // TTS functionality
  final FlutterTts flutterTts = FlutterTts();
  bool isPlaying = false;
  bool isTtsInitialized = false;

  // Animation controllers
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Image loading state
  bool imageLoaded = false;
  bool imageError = false;

  // Details visibility
  bool showExtendedDetails = false;

  @override
  void initState() {
    super.initState();
    initTts();
    initAnimations();
  }

  void initAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    // Start animations
    _fadeController.forward();
    _slideController.forward();
  }

  void initTts() async {
    try {
      // Configure TTS for Telugu
      await flutterTts.setLanguage('te-IN'); // Telugu language code
      await flutterTts.setPitch(1.0);
      await flutterTts.setSpeechRate(0.8);
      await flutterTts.setVolume(1.0);

      // Set up event handlers
      flutterTts.setStartHandler(() {
        if (mounted) {
          setState(() {
            isPlaying = true;
          });
        }
      });

      flutterTts.setCompletionHandler(() {
        if (mounted) {
          setState(() {
            isPlaying = false;
          });
        }
      });

      flutterTts.setCancelHandler(() {
        if (mounted) {
          setState(() {
            isPlaying = false;
          });
        }
      });

      flutterTts.setErrorHandler((msg) {
        if (mounted) {
          setState(() {
            isPlaying = false;
          });
          // Try fallback to English
          _speakWithFallback();
        }
      });

      setState(() {
        isTtsInitialized = true;
      });
    } catch (e) {
      debugPrint('TTS initialization error: $e');
    }
  }

  Future<void> _speakWithFallback() async {
    try {
      await flutterTts.setLanguage('en-US');
      await flutterTts.speak(widget.bird.name);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Telugu TTS not available, using English'),
            duration: Duration(seconds: 2),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Text-to-speech not available'),
            duration: Duration(seconds: 2),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> speakTeluguName() async {
    if (!isTtsInitialized) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('TTS is initializing, please wait...'),
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }

    try {
      if (isPlaying) {
        await flutterTts.stop();
      } else {
        // Provide haptic feedback
        HapticFeedback.lightImpact();
        
        // Try Telugu first
        await flutterTts.setLanguage('te-IN');
        await flutterTts.speak(widget.bird.teluguName);
      }
    } catch (e) {
      debugPrint('TTS speak error: $e');
      _speakWithFallback();
    }
  }

  Future<void> openBirdInfo() async {
    try {
      final Uri url = Uri.parse(widget.bird.infoUrl);
      
      // Provide haptic feedback
      HapticFeedback.lightImpact();
      
      // Launch URL
      if (await canLaunchUrl(url)) {
        await launchUrl(
          url, 
          mode: LaunchMode.externalApplication,
        );
      } else {
        throw 'Could not launch URL';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open link: ${widget.bird.infoUrl}'),
            duration: const Duration(seconds: 3),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'Copy',
              textColor: Colors.white,
              onPressed: () {
                Clipboard.setData(ClipboardData(text: widget.bird.infoUrl));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Link copied to clipboard'),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
            ),
          ),
        );
      }
    }
  }

  void _toggleExtendedDetails() {
    setState(() {
      showExtendedDetails = !showExtendedDetails;
    });
    HapticFeedback.selectionClick();
  }

  Widget _buildImageWidget() {
    return FutureBuilder<void>(
      future: precacheImage(AssetImage(widget.bird.imagePath), context),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done && 
            snapshot.error == null) {
          // Image loaded successfully
          return Image.asset(
            widget.bird.imagePath,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          );
        } else if (snapshot.hasError) {
          // Image failed to load
          return Container(
            color: Colors.grey[800],
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.broken_image,
                    size: 80,
                    color: Colors.white54,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Image not found',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.bird.name,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'File: ${widget.bird.imagePath}',
                    style: const TextStyle(
                      color: Colors.white30,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        } else {
          // Loading
          return Container(
            color: Colors.grey[900],
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Loading ${widget.bird.name}...',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      },
    );
  }

  @override
  void dispose() {
    flutterTts.stop();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    
    return Container(
      width: screenSize.width,
      height: screenSize.height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background image
          _buildImageWidget(),
          
          // Gradient overlay for better text readability
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.transparent,
                  Colors.black.withOpacity(0.3),
                  Colors.black.withOpacity(0.8),
                ],
                stops: const [0.0, 0.4, 0.7, 1.0],
              ),
            ),
          ),
          
          // Content overlay
          if (widget.showDetails)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Main bird information
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Telugu name (prominent)
                                  Text(
                                    widget.bird.teluguName,
                                    style: const TextStyle(
                                      fontSize: 48,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      height: 1.1,
                                      shadows: [
                                        Shadow(
                                          blurRadius: 15.0,
                                          color: Colors.black,
                                          offset: Offset(2.0, 2.0),
                                        ),
                                      ],
                                    ),
                                  ),
                                  
                                  const SizedBox(height: 8),
                                  
                                  // English name
                                  Text(
                                    widget.bird.name,
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white.withOpacity(0.9),
                                      shadows: const [
                                        Shadow(
                                          blurRadius: 10.0,
                                          color: Colors.black,
                                          offset: Offset(1.0, 1.0),
                                        ),
                                      ],
                                    ),
                                  ),
                                  
                                  // Scientific name (if available)
                                  if (widget.bird.scientificName != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: Text(
                                        widget.bird.scientificName!,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontStyle: FontStyle.italic,
                                          color: Colors.white.withOpacity(0.7),
                                          shadows: const [
                                            Shadow(
                                              blurRadius: 8.0,
                                              color: Colors.black,
                                              offset: Offset(1.0, 1.0),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            
                            // Favorite indicator
                            if (widget.bird.isFavorite)
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.8),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Icon(
                                  Icons.favorite,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                          ],
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Extended details (expandable)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: showExtendedDetails ? null : 0,
                          child: showExtendedDetails
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Description
                                    if (widget.bird.description != null)
                                      Padding(
                                        padding: const EdgeInsets.only(bottom: 12.0),
                                        child: Text(
                                          widget.bird.description!,
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.white.withOpacity(0.9),
                                            height: 1.4,
                                            shadows: const [
                                              Shadow(
                                                blurRadius: 8.0,
                                                color: Colors.black,
                                                offset: Offset(1.0, 1.0),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    
                                    // Habitat information
                                    if (widget.bird.habitat != null)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.green.withOpacity(0.8),
                                          borderRadius: BorderRadius.circular(15),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.location_on,
                                              color: Colors.white,
                                              size: 16,
                                            ),
                                            const SizedBox(width: 4),
                                            Flexible(
                                              child: Text(
                                                widget.bird.habitat!,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    
                                    const SizedBox(height: 16),
                                  ],
                                )
                              : null,
                        ),
                        
                        // Action buttons row
                        Row(
                          children: [
                            // TTS Button
                            Container(
                              decoration: BoxDecoration(
                                color: isPlaying 
                                    ? Colors.orange.withOpacity(0.9)
                                    : Colors.blue.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(25),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: IconButton(
                                onPressed: isTtsInitialized ? speakTeluguName : null,
                                icon: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  child: Icon(
                                    isPlaying ? Icons.stop : Icons.volume_up,
                                    key: ValueKey(isPlaying),
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                                tooltip: isPlaying 
                                    ? 'Stop pronunciation'
                                    : 'Pronounce in Telugu',
                              ),
                            ),
                            
                            const SizedBox(width: 16),
                            
                            // Info Button
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(25),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: IconButton(
                                onPressed: openBirdInfo,
                                icon: const Icon(
                                  Icons.info_outline,
                                  color: Colors.white,
                                  size: 28,
                                ),
                                tooltip: 'Learn more about this bird',
                              ),
                            ),
                            
                            const Spacer(),
                            
                            // Details toggle button
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.purple.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(25),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: IconButton(
                                onPressed: _toggleExtendedDetails,
                                icon: AnimatedRotation(
                                  turns: showExtendedDetails ? 0.5 : 0.0,
                                  duration: const Duration(milliseconds: 300),
                                  child: const Icon(
                                    Icons.expand_more,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                                tooltip: showExtendedDetails 
                                    ? 'Hide details'
                                    : 'Show details',
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          
          // Loading overlay for TTS initialization
          if (!isTtsInitialized)
            Positioned(
              top: 60,
              right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Initializing TTS...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}