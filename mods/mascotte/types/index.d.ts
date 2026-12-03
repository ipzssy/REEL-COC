export type Fenetre = { kind: string; percentUsed: number; resetsAt?: string }

declare module 'claude-code' {
  interface PluginState {
    mascotte: { fenetres: Fenetre[] | null; masque: boolean }
  }
}
