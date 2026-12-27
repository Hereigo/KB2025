There are several ways to display video from an Android or Linux mobile device on a TV. The best option depends on whether you want wireless streaming, screen mirroring, or a wired connection.

1. Wireless options

Verify Your Identity

1. Google Cast / Chromecast

- Stream video directly from Android apps to TV.
- Works with YouTube, Netflix, VLC (with compatible casting), etc.
- TV needs Chromecast, Google TV, or built-in Google Cast.
- Usually better quality than screen mirroring.

Как подключить телевизор к смартфону: Wi-Fi, HDMI, Miracast и беспроводные способы

2. Miracast / Wireless Display

- Mirrors your entire phone screen.
- Can display videos, games, apps and presentations.
- Supported by some Android phones and smart TVs.
- Linux support is more complicated.

Con AiVideos ASUSTOR rivoluziona la fruizione dei video su NAS - Batista70

3. DLNA / UPnP

- Stream video files over local Wi-Fi.
- TV acts as a media player.
- Android apps: VLC, BubbleUPnP.
- Linux: ReadyMedia (MiniDLNA), Kodi, Rygel.
- No need to mirror the phone screen.

scrcpy Alternatives: Top 12 Screen Mirroring Apps | AlternativeTo

4. KDE Connect / local network streaming

- Useful for Android and Linux integration.
- Can transfer video files to another device.
- For actual TV playback, combine with VLC, Kodi or a DLNA server.

2. Wired options

Ugreen kabel przewód HDMI - USB Typ C 4K 60 Hz 1,5 m czarno-szary (MM142 50570) w Sklepie Ugreen.pl

5. USB-C to HDMI

- Direct video output to TV.
- Low latency and no Wi-Fi required.
- Requires USB-C DisplayPort Alt Mode support on the phone.
- Not all Android phones support it.

Micro HDMI Male to HDMI Female Adapter - UGREEN – Ugreen India

6. HDMI through a compatible adapter

- Some older devices support MHL or SlimPort.
- Requires compatible phone hardware and adapter.

3. Linux-specific possibilities

If you're using Linux on a phone (for example, postmarketOS, Ubuntu Touch, Mobian, or Droidian):

Technology | Linux support | Purpose
--- | --- | ---
DLNA/UPnP | Good | Stream files to TV
Kodi | Good | Media center
VLC | Good | Video playback and network streaming
HDMI | Device-dependent | Direct display
Miracast | Limited | Wireless screen mirroring
Chromecast | Possible | Cast compatible media
RTSP / HTTP | Good | Stream video over network

4. Which option should you choose?

Your goal | Recommended
Play local video files on TV | DLNA or Kodi
Mirror entire Android screen | Miracast
Stream YouTube / Netflix | Google Cast
Lowest latency | USB-C HDMI
Linux phone to TV | HDMI or DLNA
No internet connection | HDMI or local Wi-Fi DLNA

A few questions to narrow it down

I can suggest a practical setup, including open-source solutions.

1. What is your mobile OS?

Android

Linux (postmarketOS / Mobian / Ubuntu Touch)

Android and Linux Both Android and Linux

2. What kind of TV do you have?

Android TV / Google TV Android TV / Google TV

Samsung / LG Smart TV

Regular TV with HDMI (not Smart TV)

TV with Chromecast

3. What do you want to do?

Play local video files

Mirror entire phone screen

Stream YouTube and online video Stream YouTube and online video

Use phone as a wireless media server

4. Network availability

Same Wi-Fi network available Same Wi-Fi network available

No Wi-Fi, but HDMI is possible

No internet, but local Wi-Fi possible

---

For your setup, I recommend Google Cast as the primary solution, with the TV's native apps as a fallback and Kodi/VLC for Linux.

Since your Android phone, Linux device and Android TV are on the same Wi-Fi network, you can avoid cables and additional hardware.

Recommended setup

Your streaming architecture

Android phone

YouTube app · Browser · Streaming apps

Same local Wi-Fi network

Linux

Chromium · VLC · Kodi

Android TV

Google Cast receiver

1. Android → Android TV

Best and easiest optionFor YouTube and supported streaming apps:

1. Open YouTube on your Android phone.
2. Make sure YouTube is running on your TV.
3. Tap the Cast icon in the phone app.
4. Select your Android TV.
5. Start playing a video.

The TV streams the video directly from the internet. Your phone acts as a remote control, so you can lock the phone or use other apps.

Instructions: Google's YouTube casting guide (https://support.google.com/youtube/answer/7640706?co=GENIE.Platform%3DAndroid&hl=en&utm_source=chatgpt.com).

For other apps, look for the Google Cast icon.

Google Cast Help

+1

2. Linux → Android TV

There are two useful approaches.

Option A: Chrome / Chromium casting

Recommended for online videoHow to Cast Desktop to Chromecast for PC and Mac - MashTips

mashtips.com (https://mashtips.com/how-to-cast-desktop-to-chromecast-for-pc-and-mac/?utm_source=chatgpt.com)

1. Install Chrome or Chromium on Linux.
2. Open YouTube or another video website.
3. Open the browser menu.
4. Select Cast (if available).
5. Select your Android TV.

You can cast a browser tab or, where supported, send media directly to the TV.

Google's instructions: Cast from Chrome to TV (https://support.google.com/googlecast/answer/3228332?co=GENIE.Platform%3DAndroid&hl=en-GB&utm_source=chatgpt.com).

Important: Google's documented desktop procedure is for Chrome. Chromium builds on Linux can differ in Cast support, so test device discovery before relying on it.

Option B: Use the TV's native apps

For many online services, this is actually the most reliable solution:

- Open YouTube directly on Android TV.
- Use the TV's browser or streaming app where available.
- Control playback with your phone or a remote-control app.

This avoids Linux browser compatibility and DRM problems.

3. My recommended software combination

Device | Software | Purpose
Android | YouTube | Direct casting
Android | Google Home | TV/device management
Linux | Chrome | Online video casting
Linux | Chromium | Alternative browser
Android TV | YouTube | Native playback
Android TV | Kodi | Media center

4. Network configuration

For reliable streaming:

- Connect all devices to the same Wi-Fi network.
- Prefer 5 GHz Wi-Fi if available.
- Make sure your router doesn't have AP/client isolation enabled.
- Avoid guest Wi-Fi networks.
- Keep Android TV's Google Cast service enabled.

If the TV doesn't appear, check that the router allows devices on the Wi-Fi network to discover each other.

5. One important distinction

There are two ways to stream:

Chromecast built-in - Learn - TV

Direct casting

TV fetches video directly from the internet.

- Better battery life
- Phone can be used independently
- Usually better performance

Cast a Windows 11 Laptop to TV: Miracast Wireless or HDMI Guide | Windows Forum

Screen mirroring

Phone or computer sends its screen to TV.

- Displays almost anything
- More latency
- More battery and CPU usage

I would prioritize direct casting.

One question about your Linux setup

Which Linux environment are you using?

Linux distribution

Ubuntu / Debian Ubuntu / Debian

Arch Linux

postmarketOS

Mobian

Ubuntu Touch

Other Linux

Preferred browser

Chromium Chromium

Google Chrome

Firefox

---

