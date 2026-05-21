export type UserRole = 'client' | 'cfp' | 'admin' | 'compliance_officer';

export type LifeStage =
  | 'early_career'
  | 'mid_career'
  | 'pre_retirement'
  | 'retirement'
  | 'legacy_planning';

export type CommunicationStyle =
  | 'direct_analytical'
  | 'collaborative_educational'
  | 'relationship_focused'
  | 'hands_off_periodic';

export type MatchStatus =
  | 'proposed'
  | 'client_accepted'
  | 'cfp_accepted'
  | 'active'
  | 'declined'
  | 'terminated';

export interface Match {
  id: string;
  clientId: string;
  cfpId: string;
  status: MatchStatus;
  preTrustScore: number;
  lifeStageScore: number;
  goalsScore: number;
  communicationScore: number;
}

export interface AdvisorDisclosure {
  id: string;
  cfpId: string;
  category: string;
  title: string;
  summary: string;
  documentUrl?: string;
  effectiveDate: string;
}

export interface LinkedAccount {
  id: string;
  institutionName: string;
  status: 'pending' | 'linked' | 'error' | 'revoked' | 'expired';
  viewOnly: true;
}
