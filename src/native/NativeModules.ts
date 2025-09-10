import { NativeModules, NativeEventEmitter, Platform } from 'react-native'

const LINKING_ERROR =
  `The package '@clariti/arcgis-rn-wrapper' doesn't seem to be linked.\n` +
  (Platform.OS === 'ios'
    ? "\nMake sure you have run 'pod install' in the example/ios directory and rebuilt the app."
    : '')

function getModule<T>(name: string): T {
  const mod = (NativeModules as any)[name]
  if (!mod) throw new Error(LINKING_ERROR + `\nMissing native module: ${name}`)
  return mod as T
}

export const OfflineNative = getModule<any>('ArcGISOffline')
export const RoutingNative = getModule<any>('ArcGISRouting')

export const OfflineEvents = new NativeEventEmitter(OfflineNative)
export const RoutingEvents = new NativeEventEmitter(RoutingNative)

