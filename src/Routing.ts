import { RoutingNative, RoutingEvents } from './native/NativeModules'
import type { RouteResult, RouteStop, ProgressEvent, StatusEvent } from './types'

export type SolveRouteParams = {
  stops: RouteStop[]
  travelMode?: string
  returnDirections?: boolean
}

export type OptimizeAndSolveParams = {
  stops: RouteStop[]
  timeWindow?: { start: number; end: number }
  constraints?: Record<string, any>
}

export type SolveOfflineParams = {
  stops: RouteStop[]
  localNetworkPath: string
}

export type RouteJobHandle = {
  id: string
  onProgress: (cb: (e: ProgressEvent) => void) => () => void
  onStatus: (cb: (e: StatusEvent) => void) => () => void
  cancel: () => Promise<void>
  await: () => Promise<RouteResult>
}

export const Routing = {
  async solveRoute(params: SolveRouteParams): Promise<RouteResult> {
    return RoutingNative.solveRoute(params)
  },

  async optimizeAndSolve(params: OptimizeAndSolveParams): Promise<RouteResult> {
    return RoutingNative.optimizeAndSolve(params)
  },

  solveOffline(params: SolveOfflineParams): RouteJobHandle {
    const id: string = RoutingNative.solveOffline(params)
    return makeRouteJobHandle(id)
  },
}

function makeRouteJobHandle(id: string): RouteJobHandle {
  return {
    id,
    onProgress(cb) {
      const sub = RoutingEvents.addListener('ArcGISRoutingProgress', (e) => {
        if (e?.jobId === id) cb(e)
      })
      return () => sub.remove()
    },
    onStatus(cb) {
      const sub = RoutingEvents.addListener('ArcGISRoutingStatus', (e) => {
        if (e?.jobId === id) cb(e)
      })
      return () => sub.remove()
    },
    async cancel() {
      return RoutingNative.cancelJob?.({ id })
    },
    async await() {
      return RoutingNative.awaitJob?.({ id })
    },
  }
}

export default Routing

