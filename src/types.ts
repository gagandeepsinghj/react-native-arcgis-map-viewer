export type Viewpoint = {
  latitude: number
  longitude: number
  scale?: number
}

export type ScreenPoint = { x: number; y: number }

export type MapPoint = { latitude: number; longitude: number }

export type Graphic = {
  id: string
  geometry:
    | { type: 'point'; latitude: number; longitude: number }
    | { type: 'polyline'; paths: number[][][] }
    | { type: 'polygon'; rings: number[][][] }
  symbol?: any
  attributes?: Record<string, any>
}

export type IdentifyParams =
  | { point: ScreenPoint | MapPoint; tolerance?: number }
  | { area: { topLeft: ScreenPoint; bottomRight: ScreenPoint } }

export type IdentifyResult = {
  layerId: string
  layerName: string
  graphics: Array<{ id?: string; attributes: Record<string, any> }>
}

export type CalloutOptions = {
  id: string
  title?: string
  subtitle?: string
  coordinate: MapPoint
}

export type ProgressEvent = {
  jobId: string
  operation:
    | 'download-preplanned'
    | 'generate-on-demand'
    | 'sync'
    | 'route'
  progress: number // 0-100
}

export type StatusEvent = {
  jobId: string
  operation: ProgressEvent['operation']
  status: 'queued' | 'running' | 'succeeded' | 'failed' | 'canceled'
  error?: { code?: string | number; message: string; details?: any }
}

export type AreaInfo = {
  id: string
  title: string
  summary?: string
  extent?: { xmin: number; ymin: number; xmax: number; ymax: number }
}

export type LocalPackages = {
  maps: Array<{ id: string; path: string; title?: string }>
  basemaps: Array<{ id: string; path: string }>
  geodatabases: Array<{ id: string; path: string }>
}

export type RouteStop = { latitude: number; longitude: number; name?: string }

export type RouteLeg = {
  from: RouteStop
  to: RouteStop
  length: number // meters
  time: number // seconds
  directions?: string[]
}

export type RouteResult = {
  totalLength: number // meters
  totalTime: number // seconds
  legs: RouteLeg[]
  geometry?: { type: 'polyline'; paths: number[][][] }
}

