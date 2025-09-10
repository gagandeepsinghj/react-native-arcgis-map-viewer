import { NativeModules } from 'react-native'

const NativeAuth: any = NativeModules.ArcGISAuth

const Auth = {
  setApiKey(apiKey: string) {
    NativeAuth?.setApiKey?.(apiKey)
  },
  configureOAuth(config: { clientId: string; redirectUri: string }) {
    NativeAuth?.configureOAuth?.(config)
  },
  getApiKey(): Promise<string | undefined> {
    return NativeAuth?.getApiKey?.() ?? Promise.resolve(undefined)
  },
}

export default Auth
