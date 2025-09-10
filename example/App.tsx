import React, { useRef } from 'react'
import { SafeAreaView, Text, View, Button } from 'react-native'
import { ArcGISMapView, type ArcGISMapViewHandle, Offline, Routing, Auth } from '@clariti/arcgis-rn-wrapper'

export default function App() {
  const ref = useRef<ArcGISMapViewHandle>(null)

  return (
    <SafeAreaView style={{ flex: 1 }}>
      <View style={{ padding: 12 }}>
        <Text style={{ fontWeight: '600' }}>ArcGIS RN Wrapper Example</Text>
      </View>
      <ArcGISMapView
        ref={ref}
        style={{ flex: 1 }}
        portalUrl="https://www.arcgis.com"
        webMapId="YOUR_WEBMAP_ID"
        enableLocationDisplay
        onMapReady={() => console.log('Map ready')}
        onTap={(e) => console.log('Tap', e.nativeEvent)}
        onCalloutPress={(e) => console.log('Callout', e.nativeEvent)}
      />
      <View style={{ flexDirection: 'row', padding: 8, gap: 8 }}>
        <Button
          title="Add Pin"
          onPress={() =>
            ref.current?.addGraphics([
              {
                id: Math.random().toString(36).slice(2),
                geometry: { type: 'point', latitude: 37.7749, longitude: -122.4194 },
                attributes: { title: 'SF' },
              },
            ])
          }
        />
        <Button
          title="Identify"
          onPress={async () => {
            const res = await ref.current?.identify({ point: { x: 100, y: 200 }, tolerance: 8 })
            console.log('Identify', res)
          }}
        />
      </View>
    </SafeAreaView>
  )
}

