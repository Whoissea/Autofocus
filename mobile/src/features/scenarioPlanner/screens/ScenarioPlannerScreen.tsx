import React from 'react';
import { StyleSheet, Text, View } from 'react-native';

const STRATEGIES = ['Traditional IRA', 'Roth IRA', '401(k)', 'Tax-loss harvesting'] as const;

/** Modular scenario planner for tax-advantaged strategies. */
export function ScenarioPlannerScreen(): React.JSX.Element {
  return (
    <View style={styles.container}>
      <Text style={styles.heading}>Scenario Planner</Text>
      {STRATEGIES.map((s) => (
        <Text key={s} style={styles.module}>
          • {s}
        </Text>
      ))}
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, padding: 16 },
  heading: { fontSize: 22, fontWeight: '700', marginBottom: 12 },
  module: { fontSize: 16, color: '#334155', marginVertical: 4 },
});
