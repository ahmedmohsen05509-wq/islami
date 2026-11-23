import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:http/http.dart' as http;
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_assets.dart';
import '../../models/radio_model.dart';

class RadioTab extends StatefulWidget {
  const RadioTab({super.key});

  @override
  State<RadioTab> createState() => _RadioTabState();
}

class _RadioTabState extends State<RadioTab> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  int _selectedTabIndex = 0; // 0 for Radios, 1 for Reciters

  List<RadioChannel> _radios = [];
  List<ReciterItem> _reciters = [];

  bool _isLoadingRadios = true;
  bool _isLoadingReciters = true;

  String? _currentlyPlayingId;
  bool _isPlaying = false;
  bool _isBuffering = false;
  double _volume = 1.0;

  @override
  void initState() {
    super.initState();
    _initAudioListeners();
    _fetchRadios();
    _fetchReciters();
  }

  void _initAudioListeners() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
          _isBuffering = false;
        });
      }
    });
  }

  Future<void> _fetchRadios() async {
    try {
      final response = await http.get(
        Uri.parse('https://mp3quran.net/api/v3/radios?language=ar'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List list = data['radios'] ?? [];
        final parsed = list.map((item) {
          return RadioChannel(
            id: item['id']?.toString() ?? '',
            name: item['name'] ?? '',
            url: item['url'] ?? '',
          );
        }).where((r) => r.url.isNotEmpty).toList();

        if (mounted) {
          setState(() {
            _radios = parsed;
            _isLoadingRadios = false;
          });
        }
        return;
      }
    } catch (_) {}

    // Fallback if API fails
    if (mounted) {
      setState(() {
        _radios = [
          RadioChannel(
            id: 'r1',
            name: 'إذاعة القرآن الكريم - القاهرة',
            url: 'https://backup.qurango.net/radio/tarabeh',
          ),
          RadioChannel(
            id: 'r2',
            name: 'إذاعة الشيخ عبد الباسط عبد الصمد',
            url: 'https://backup.qurango.net/radio/abdulbasit_pad',
          ),
          RadioChannel(
            id: 'r3',
            name: 'إذاعة الشيخ محمد صديق المنشاوي',
            url: 'https://backup.qurango.net/radio/minshawi',
          ),
          RadioChannel(
            id: 'r4',
            name: 'إذاعة الشيخ مشاري العفاسي',
            url: 'https://backup.qurango.net/radio/alfany',
          ),
          RadioChannel(
            id: 'r5',
            name: 'إذاعة الشيخ ماهر المعيقلي',
            url: 'https://backup.qurango.net/radio/maher',
          ),
        ];
        _isLoadingRadios = false;
      });
    }
  }

  Future<void> _fetchReciters() async {
    try {
      final response = await http.get(
        Uri.parse('https://mp3quran.net/api/v3/reciters?language=ar'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List list = data['reciters'] ?? [];
        List<ReciterItem> parsed = [];

        for (var item in list) {
          final moshafs = item['moshaf'] as List?;
          if (moshafs != null && moshafs.isNotEmpty) {
            final server = moshafs[0]['server'] as String?;
            final rewaya = moshafs[0]['name'] as String? ?? 'حفص عن عاصم';
            if (server != null && server.isNotEmpty) {
              // Construct sample stream or radio
              parsed.add(
                ReciterItem(
                  id: item['id']?.toString() ?? '',
                  name: item['name'] ?? '',
                  rewaya: rewaya,
                  url: '${server}001.mp3',
                ),
              );
            }
          }
        }

        if (mounted) {
          setState(() {
            _reciters = parsed;
            _isLoadingReciters = false;
          });
        }
        return;
      }
    } catch (_) {}

    // Fallback if API fails
    if (mounted) {
      setState(() {
        _reciters = [
          ReciterItem(
            id: 'rec1',
            name: 'عبد الباسط عبد الصمد',
            rewaya: 'حفص عن عاصم',
            url: 'https://backup.qurango.net/radio/abdulbasit_pad',
          ),
          ReciterItem(
            id: 'rec2',
            name: 'محمود خليل الحصري',
            rewaya: 'حفص عن عاصم',
            url: 'https://backup.qurango.net/radio/hussary',
          ),
          ReciterItem(
            id: 'rec3',
            name: 'مشاري راشد العفاسي',
            rewaya: 'حفص عن عاصم',
            url: 'https://backup.qurango.net/radio/alfany',
          ),
          ReciterItem(
            id: 'rec4',
            name: 'سعود الشريم',
            rewaya: 'حفص عن عاصم',
            url: 'https://backup.qurango.net/radio/shuraym',
          ),
          ReciterItem(
            id: 'rec5',
            name: 'ماهر المعيقلي',
            rewaya: 'حفص عن عاصم',
            url: 'https://backup.qurango.net/radio/maher',
          ),
        ];
        _isLoadingReciters = false;
      });
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _togglePlay(String id, String url) async {
    if (_currentlyPlayingId == id && _isPlaying) {
      await _audioPlayer.pause();
      setState(() {
        _isPlaying = false;
      });
    } else {
      setState(() {
        _currentlyPlayingId = id;
        _isBuffering = true;
      });
      try {
        await _audioPlayer.stop();
        await _audioPlayer.play(UrlSource(url));
      } catch (e) {
        if (mounted) {
          setState(() {
            _isBuffering = false;
            _isPlaying = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تعذر تشغيل البث، يرجى المحاولة لاحقاً')),
          );
        }
      }
    }
  }

  void _setVolume(double val) {
    setState(() {
      _volume = val;
    });
    _audioPlayer.setVolume(val);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        children: [
          const SizedBox(height: 12),
          // Header Logo
          Center(
            child: Image.asset(
              AppAssets.welcome,
              height: 50,
              errorBuilder: (_, __, ___) => const Text(
                'ISLAMI',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Custom Segmented Toggle Bar (Radio / Reciters)
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedTabIndex = 0;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _selectedTabIndex == 0 ? AppColors.primary : AppColors.transparent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'Radio',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _selectedTabIndex == 0 ? AppColors.black : AppColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedTabIndex = 1;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _selectedTabIndex == 1 ? AppColors.primary : AppColors.transparent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'Reciters',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _selectedTabIndex == 1 ? AppColors.black : AppColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Stream list
          Expanded(
            child: _selectedTabIndex == 0
                ? (_isLoadingRadios
                    ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                    : _buildRadioList())
                : (_isLoadingReciters
                    ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                    : _buildRecitersList()),
          ),
        ],
      ),
    );
  }

  Widget _buildRadioList() {
    return ListView.builder(
      itemCount: _radios.length,
      itemBuilder: (context, index) {
        final item = _radios[index];
        final isSelected = _currentlyPlayingId == item.id;
        final isItemPlaying = isSelected && _isPlaying;
        final isItemBuffering = isSelected && _isBuffering;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
            image: const DecorationImage(
              image: AssetImage(AppAssets.hadithBg),
              fit: BoxFit.cover,
              opacity: 0.15,
            ),
          ),
          child: Column(
            children: [
              Text(
                item.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Janna',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isItemBuffering)
                    const Padding(
                      padding: EdgeInsets.all(10.0),
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          color: AppColors.black,
                          strokeWidth: 3,
                        ),
                      ),
                    )
                  else
                    IconButton(
                      onPressed: () => _togglePlay(item.id, item.url),
                      icon: Icon(
                        isItemPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                        color: AppColors.black,
                        size: 48,
                      ),
                    ),
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: () {
                      _setVolume(_volume == 0 ? 1.0 : 0.0);
                    },
                    icon: Icon(
                      _volume == 0 ? Icons.volume_off : Icons.volume_up,
                      color: AppColors.black,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecitersList() {
    return ListView.builder(
      itemCount: _reciters.length,
      itemBuilder: (context, index) {
        final item = _reciters[index];
        final isSelected = _currentlyPlayingId == item.id;
        final isItemPlaying = isSelected && _isPlaying;
        final isItemBuffering = isSelected && _isBuffering;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
            image: const DecorationImage(
              image: AssetImage(AppAssets.hadithBg),
              fit: BoxFit.cover,
              opacity: 0.15,
            ),
          ),
          child: Column(
            children: [
              Text(
                item.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Janna',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.rewaya,
                style: const TextStyle(
                  color: AppColors.black,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isItemBuffering)
                    const Padding(
                      padding: EdgeInsets.all(10.0),
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          color: AppColors.black,
                          strokeWidth: 3,
                        ),
                      ),
                    )
                  else
                    IconButton(
                      onPressed: () => _togglePlay(item.id, item.url),
                      icon: Icon(
                        isItemPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                        color: AppColors.black,
                        size: 48,
                      ),
                    ),
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: () {
                      _setVolume(_volume == 0 ? 1.0 : 0.0);
                    },
                    icon: Icon(
                      _volume == 0 ? Icons.volume_off : Icons.volume_up,
                      color: AppColors.black,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
