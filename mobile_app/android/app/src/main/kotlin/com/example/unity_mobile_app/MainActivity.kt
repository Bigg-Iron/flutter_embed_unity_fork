package com.example.unity_mobile_app

import com.learntoflutter.flutter_embed_unity_android.unity.FakeUnityPlayerActivity

// FakeUnityPlayerActivity (which itself extends FlutterActivity) gives the embedded Unity
// player the `mUnityPlayer` field it expects to find on its host activity - required for
// Unity's ARFoundation / XR plugins to initialize without crashing. See the flutter_embed_unity
// README section "If you're using XR (VR / AR) on Android" for details.
class MainActivity : FakeUnityPlayerActivity()

