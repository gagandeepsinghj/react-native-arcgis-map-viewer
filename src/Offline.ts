import { OfflineNative, OfflineEvents } from './native/NativeModules'
import type {
  AreaInfo,
  LocalPackages,
  ProgressEvent,
  StatusEvent,
} from './types'

export type ListPreplannedAreasParams = {
  portalUrl: string
  webMapId: string
}

export type DownloadPreplannedParams = {
  areaId: string
  targetPath: string
}

export type GenerateOnDemandParams = {
  aoi: { xmin: number; ymin: number; xmax: number; ymax: number }
  levelOfDetail?: number
  includeBasemap?: boolean
  targetPath: string
}

export type SyncParams = {
  geodatabasePath: string
  direction: 'download' | 'upload' | 'both'
}

export type JobHandle = {
  id: string
  onProgress: (cb: (e: ProgressEvent) => void) => () => void
  onStatus: (cb: (e: StatusEvent) => void) => () => void
  cancel: () => Promise<void>
}

export const Offline = {
  async listPreplannedAreas(
    params: ListPreplannedAreasParams,
  ): Promise<AreaInfo[]> {
    return OfflineNative.listPreplannedAreas(params)
  },

  downloadPreplannedArea(params: DownloadPreplannedParams): JobHandle {
    const id: string = OfflineNative.downloadPreplannedArea(params)
    return makeJobHandle(id, 'download-preplanned')
  },

  generateOnDemand(params: GenerateOnDemandParams): JobHandle {
    const id: string = OfflineNative.generateOnDemand(params)
    return makeJobHandle(id, 'generate-on-demand')
  },

  sync(params: SyncParams): JobHandle {
    const id: string = OfflineNative.sync(params)
    return makeJobHandle(id, 'sync')
  },

  async enumerateDownloads(): Promise<LocalPackages> {
    return OfflineNative.enumerateDownloads()
  },

  async removeDownload(params: { id: string }): Promise<void> {
    return OfflineNative.removeDownload(params)
  },

  async getPaths(): Promise<LocalPackages> {
    return OfflineNative.getPaths?.() ?? { maps: [], basemaps: [], geodatabases: [] }
  },
}

function makeJobHandle(id: string, operation: ProgressEvent['operation']): JobHandle {
  return {
    id,
    onProgress(cb) {
      const sub = OfflineEvents.addListener('ArcGISOfflineProgress', (e) => {
        if (e?.jobId === id && e?.operation === operation) cb(e)
      })
      return () => sub.remove()
    },
    onStatus(cb) {
      const sub = OfflineEvents.addListener('ArcGISOfflineStatus', (e) => {
        if (e?.jobId === id && e?.operation === operation) cb(e)
      })
      return () => sub.remove()
    },
    async cancel() {
      return OfflineNative.cancelJob?.({ id })
    },
  }
}

export default Offline

