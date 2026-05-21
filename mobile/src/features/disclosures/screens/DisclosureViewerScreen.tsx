import React from 'react';
import { StyleSheet, Text, View } from 'react-native';

/** Reg BI / Form ADV disclosure module — transparent advisor profiles. */
export function DisclosureViewerScreen(): React.JSX.Element {
  return (
    <View style={styles.container}>
      <Text style={styles.heading}>Advisor Disclosures</Text>
      <Text style={styles.copy}>
        Review fee schedules, conflicts of interest, and fiduciary status before accepting a match.
      </Text>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, padding: 16 },
  heading: { fontSize: 22, fontWeight: '700' },
  copy: { marginTop: 8, color: '#64748b', lineHeight: 22 },
});
