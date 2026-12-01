/** Spin-up frame of the welcome disc; SPIN_FRAMES and above means at rest. */
export type DiscFrame = number

declare module 'claude-code' {
  interface PluginState {
    'ares-grid-disc': { frame: DiscFrame }
  }
}
