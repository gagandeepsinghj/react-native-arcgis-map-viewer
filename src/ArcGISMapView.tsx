import React, { forwardRef, useImperativeHandle, useRef } from 'react'
import { findNodeHandle, UIManager } from 'react-native'
import NativeView, { ArcGISMapViewNativeProps } from './ArcGISMapViewNativeComponent'
import type {
  Viewpoint,
  Graphic,
  IdentifyParams,
  IdentifyResult,
  CalloutOptions,
} from './types'

export type ArcGISMapViewProps = ArcGISMapViewNativeProps

export type ArcGISMapViewHandle = {
  setViewpoint: (vp: Viewpoint) => void
  addGraphics: (graphics: Graphic[]) => void
  updateGraphic: (id: string, changes: Partial<Graphic>) => void
  removeGraphic: (id: string) => void
  identify: (params: IdentifyParams) => Promise<IdentifyResult[]>
  showCalloutAt: (opts: CalloutOptions) => void
  hideCallout: () => void
}

const COMMANDS = {
  setViewpoint: 'setViewpoint',
  addGraphics: 'addGraphics',
  updateGraphic: 'updateGraphic',
  removeGraphic: 'removeGraphic',
  showCallout: 'showCallout',
  hideCallout: 'hideCallout',
  identify: 'identify',
}

export const ArcGISMapView = forwardRef<ArcGISMapViewHandle, ArcGISMapViewProps>(
  (props, ref) => {
    const nativeRef = useRef(null)

    useImperativeHandle(ref, () => ({
      setViewpoint(vp) {
        dispatch(COMMANDS.setViewpoint, vp)
      },
      addGraphics(g) {
        dispatch(COMMANDS.addGraphics, g)
      },
      updateGraphic(id, changes) {
        dispatch(COMMANDS.updateGraphic, { id, changes })
      },
      removeGraphic(id) {
        dispatch(COMMANDS.removeGraphic, { id })
      },
      identify(params) {
        return dispatchAsync(COMMANDS.identify, params)
      },
      showCalloutAt(opts) {
        dispatch(COMMANDS.showCallout, opts)
      },
      hideCallout() {
        dispatch(COMMANDS.hideCallout, null)
      },
    }))

    const viewId = () => findNodeHandle(nativeRef.current) as number

    function dispatch(command: string, payload: any) {
      UIManager.dispatchViewManagerCommand(viewId(), command, [payload])
    }

    function dispatchAsync<T = any>(command: string, payload: any): Promise<T> {
      const requestId = Math.random().toString(36).slice(2)
      return new Promise((resolve, reject) => {
        const success = `${command}:success:${requestId}`
        const failure = `${command}:failure:${requestId}`
        // We will piggyback on onMapReady event emitter in native for simplicity here.
        // In a full implementation, use a separate event emitter per view.
        const onSuccess = (e: any) => {
          if (e.nativeEvent?.channel === success) {
            cleanup()
            resolve(e.nativeEvent.result)
          }
        }
        const onFailure = (e: any) => {
          if (e.nativeEvent?.channel === failure) {
            cleanup()
            reject(e.nativeEvent.error)
          }
        }
        const cleanup = () => {
          // no-op placeholder
        }
        UIManager.dispatchViewManagerCommand(viewId(), command, [
          { requestId, payload },
        ])
      })
    }

    return <NativeView ref={nativeRef} {...props} />
  },
)

ArcGISMapView.displayName = 'ArcGISMapView'

export default ArcGISMapView

