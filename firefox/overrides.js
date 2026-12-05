/****************************************************************************
 * OVERRIDES                                                                *
****************************************************************************/

// Vertical Tabs
user_pref("sidebar.revamp", true);
user_pref("sidebar.verticalTabs", true);
user_pref("sidebar.visibility", "expand-on-hover");
user_pref("sidebar.animation.expand-on-hover.duration-ms", 200);
user_pref("sidebar.animation.expand-on-hover.delay-duration-ms", 100);

// Global AI Settings
user_pref("browser.ai.control.default", "blocked");
user_pref("browser.ml.enable", true);

// Translations and Link Preview
user_pref("browser.ai.control.translations", "available");
user_pref("browser.translations.enable", true);
user_pref("browser.ai.control.linkPreviewKeyPoints", "enabled");
user_pref("browser.ml.linkPreview.enabled", true);
user_pref("browser.ml.linkPreview.optin", true);

// Tab Groups and Smart Window
user_pref("browser.ai.control.smartTabGroups", "blocked");
user_pref("browser.tabs.groups.smart.enabled", false);
user_pref("browser.tabs.groups.smart.userEnabled", false);
user_pref("browser.tabs.groups.smart.optin", false);
user_pref("browser.ai.control.smartWindow", "blocked");
user_pref("browser.smartwindow.enabled", false);
user_pref("browser.ml.chat.shortcuts.smartwindow", false);

// PDF Alt Text and Sidebar Chatbot
user_pref("browser.ai.control.pdfjsAltText", "blocked");
user_pref("pdfjs.enableGuessAltText", false);
user_pref("pdfjs.enableAltTextModelDownload", false);
user_pref("browser.ai.control.sidebarChatbot", "blocked");
user_pref("browser.ml.chat.enabled", false);
user_pref("browser.ml.chat.menu", false);
user_pref("browser.ml.chat.page", false);
user_pref("browser.ml.chat.provider", "");
user_pref("extensions.ml.enabled", false);
