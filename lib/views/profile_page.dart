import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shivathuli/services/FontSizeProvider.dart';

// ---------------- Main Settings Page ----------------
class ProfileSettingsPage extends StatelessWidget {
  const ProfileSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
      ),
      // ✅ Added padding for better visual spacing from the screen edges
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: ListView(
          children: const [
            SettingsTile(
              icon: Icons.person_outline,
              title: "Profile Setting",
              destination: ProfilePage(),
            ),
            SettingsTile(
              icon: Icons.palette_outlined,
              title: "Theme Setting",
              destination: ThemeSettingPage(),
            ),
            SettingsTile(
              icon: Icons.text_fields_outlined,
              title: "Font Setting",
              destination: FontSettingPage(),
            ),
            SettingsTile(
              icon: Icons.timer_outlined,
              title: "Timer Setting",
              destination: TimerSettingPage(),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- Generic Reusable Tile ----------------
class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget destination;

  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    required this.destination,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.deepOrange, size: 24),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black54),
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => destination));
      },
    );
  }
}

// ---------------- Profile Page ----------------
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        // ✅ REMOVED: `backgroundColor` to inherit from the app's global theme.
      ),
      body: const Center(
        child: Text("User Profile Info Here", style: TextStyle(fontSize: 18)),
      ),
    );
  }
}

// ---------------- Theme Page ----------------
class ThemeSettingPage extends StatelessWidget {
  const ThemeSettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Theme Setting"),
        // ✅ REMOVED: `backgroundColor` to inherit from the app's global theme.
      ),
      body: const Center(
        child: Text("Theme Options Here", style: TextStyle(fontSize: 18)),
      ),
    );
  }
}

// ---------------- Font Page ----------------
class FontSettingPage extends StatelessWidget {
  const FontSettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final fontSizeProvider = Provider.of<FontSizeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Font Setting"),
        // ✅ REMOVED: `backgroundColor` to inherit from the app's global theme.
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    '''நமச்சிவாய வாஅழ்க! நாதன் தாள் வாழ்க!
இமமப் பபாழுதும் என் பநஞ்சில் நீங்காதான் தாள் வாழ்க!
ககாகழி ஆண்ட குருமணி தன் தாள் வாழ்க!
ஆகமம் ஆகிநின்று அண்ணிப்பான் தாள் வாழ்க!
ஏகன், அகநகன், இமைவன், அடி வாழ்க!
கவகம் பகடுத்து ஆண்ட கவந்தன் அடி பவல்க!
பிைப்பு அறுக்கும் பிஞ்ஞகன் தன் பபய் கழல்கள் பவல்க!
புைத்தார்க்குச் கசகயான் தன் பூம் கழல்கள் பவல்க!
கரம் குவிவார் உள் மகிழும் ககான் கழல்கள் பவல்க!
சிரம் குவிவார் ஓங்குவிக்கும் சீகரான் கழல் பவல்க!''',
                    style: TextStyle(
                      // Use a base font size and multiply by the scale factor
                      fontSize: 16 * fontSizeProvider.textScale,
                      height: 1.5, // Improved line spacing
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Font Size (உரையின் அளவு)",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Slider(
              value: fontSizeProvider.textScale,
              min: 0.8,
              max: 1.8,
              divisions: 10,
              label: (fontSizeProvider.textScale * 100).toStringAsFixed(0),
              activeColor: Colors.deepOrange,
              onChanged: (value) {
                fontSizeProvider.updateTextScale(value);
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- Timer Page ----------------
class TimerSettingPage extends StatelessWidget {
  const TimerSettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Timer Setting"),
        // ✅ REMOVED: `backgroundColor` to inherit from the app's global theme.
      ),
      body: const Center(
        child: Text("Timer Options Here", style: TextStyle(fontSize: 18)),
      ),
    );
  }
}