import React from 'react';
import { StyleSheet, Text, View } from 'react-native';

/** Pre-Trust weighted advisor discovery (life-stage, goals, communication). */
export function MatchDiscoveryScreen(): React.JSX.Element {
  return (
    <View style={styles.container}>
      <Text style={styles.heading}>Find Your CFP</Text>
      <Text style={styles.copy}>
        Matches are ranked by life-stage fit, financial goals alignment, and communication style compatibility.
      </Text>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, padding: 16 },
  heading: { fontSize: 22, fontWeight: '700' },
  copy: { marginTop: 8, color: '#64748b', lineHeight: 22 },
});
