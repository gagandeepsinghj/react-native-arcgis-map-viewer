import { requireNativeComponent, ViewProps } from 'react-native'

export type ArcGISMapViewNativeProps = ViewProps & {
  portalUrl?: string
  webMapId?: string
  mmpkPath?: string
  vtpkPath?: string
  geodatabasePaths?: string[]
  initialViewpoint?: { latitude: number; longitude: number; scale?: number }
  enableLocationDisplay?: boolean
  allowRotation?: boolean
  allowZoom?: boolean
  onMapReady?: () => void
  onTap?: (e: { nativeEvent: { mapPoint: any; screenPoint: any } }) => void
  onLongPress?: (e: { nativeEvent: { mapPoint: any; screenPoint: any } }) => void
  onCalloutPress?: (e: { nativeEvent: { id: string } }) => void
}

export default requireNativeComponent<ArcGISMapViewNativeProps>(
  'ArcGISMapView',
)

