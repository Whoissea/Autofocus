import React from 'react';
import { SafeAreaView, StatusBar, StyleSheet, Text, View } from 'react-native';
import { COMPLIANCE_BANNER } from '../constants/compliance';

export function App(): React.JSX.Element {
  return (
    <SafeAreaView style={styles.root}>
      <StatusBar barStyle="dark-content" />
      <View style={styles.banner}>
        <Text style={styles.bannerText}>{COMPLIANCE_BANNER}</Text>
      </View>
      <Text style={styles.title}>Pre-Trust Platform</Text>
      <Text style={styles.subtitle}>CFP Marketplace — planning & monitoring only</Text>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, padding: 16, backgroundColor: '#f8fafc' },
  banner: { backgroundColor: '#fef3c7', padding: 12, borderRadius: 8, marginBottom: 16 },
  bannerText: { fontSize: 12, color: '#92400e' },
  title: { fontSize: 24, fontWeight: '700', color: '#0f172a' },
  subtitle: { fontSize: 14, color: '#64748b', marginTop: 8 },
});
