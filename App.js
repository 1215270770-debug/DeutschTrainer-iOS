import React, { useState } from 'react';
import { SafeAreaView, View, Text, Pressable, StyleSheet, ActivityIndicator, BackHandler } from 'react-native';
import { WebView } from 'react-native-webview';

const APP_URL = 'https://ais-dev-4rzcw64ffenikhditbeurr-711856261975.europe-west2.run.app';

export default function App() {
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(false);
  const [webview, setWebview] = useState(null);

  React.useEffect(() => {
    const sub = BackHandler.addEventListener('hardwareBackPress', () => {
      if (webview) { webview.goBack(); return true; }
      return false;
    });
    return () => sub.remove();
  }, [webview]);

  return (
    <SafeAreaView style={styles.root}>
      <View style={styles.header}>
        <Text style={styles.brand}>DeutschTrainer</Text>
        <Text style={styles.subtitle}>德语学习工作台</Text>
        <View style={styles.actions}>
          <Pressable style={styles.action} onPress={() => webview?.reload()}>
            <Text style={styles.actionText}>重新加载</Text>
          </Pressable>
          <Pressable style={styles.action} onPress={() => webview?.goBack()}>
            <Text style={styles.actionText}>返回</Text>
          </Pressable>
        </View>
      </View>
      <View style={styles.content}>
        {loading && <View style={styles.loading}><ActivityIndicator size="large" /><Text style={styles.note}>正在打开德语学习工作台…</Text></View>}
        {error && <View style={styles.error}><Text style={styles.errorTitle}>网页暂时无法加载</Text><Text style={styles.note}>请检查网络连接，或点击“重新加载”。</Text></View>}
        <WebView
          ref={setWebview}
          source={{ uri: APP_URL }}
          style={styles.webview}
          onLoadStart={() => { setLoading(true); setError(false); }}
          onLoadEnd={() => setLoading(false)}
          onError={() => { setLoading(false); setError(true); }}
          javaScriptEnabled
          domStorageEnabled
          allowsBackForwardNavigationGestures
          setSupportMultipleWindows={false}
          sharedCookiesEnabled
          thirdPartyCookiesEnabled
          originWhitelist={['https://*', 'http://*']}
        />
      </View>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: '#ffffff' },
  header: { paddingHorizontal: 16, paddingTop: 8, paddingBottom: 10, borderBottomWidth: 1, borderBottomColor: '#e5e7eb' },
  brand: { fontSize: 20, fontWeight: '700', color: '#111827' },
  subtitle: { marginTop: 2, color: '#6b7280', fontSize: 12 },
  actions: { flexDirection: 'row', gap: 10, marginTop: 9 },
  action: { paddingVertical: 6, paddingHorizontal: 12, borderRadius: 8, backgroundColor: '#f3f4f6' },
  actionText: { color: '#111827', fontWeight: '600', fontSize: 13 },
  content: { flex: 1 },
  webview: { flex: 1, backgroundColor: '#fff' },
  loading: { position: 'absolute', zIndex: 2, top: 24, left: 0, right: 0, alignItems: 'center', gap: 8 },
  error: { position: 'absolute', zIndex: 2, top: 24, left: 16, right: 16, alignItems: 'center' },
  errorTitle: { fontSize: 16, fontWeight: '700', color: '#b91c1c' },
  note: { marginTop: 8, color: '#6b7280', fontSize: 13, textAlign: 'center' }
});
