import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { BANK_LINK_DISCLAIMER, COMPLIANCE_BANNER } from '../../../constants/compliance';

/** UI disclaimer required before Plaid Link (view-only planning use case). */
export function ViewOnlyDisclaimer(): React.JSX.Element {
  return (
    <View style={styles.box}>
      <Text style={styles.banner}>{COMPLIANCE_BANNER}</Text>
      <Text style={styles.body}>{BANK_LINK_DISCLAIMER}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  box: { padding: 16, backgroundColor: '#fff', borderRadius: 8, borderWidth: 1, borderColor: '#e2e8f0' },
  banner: { fontWeight: '600', color: '#b45309', marginBottom: 8 },
  body: { fontSize: 14, color: '#334155', lineHeight: 20 },
});
