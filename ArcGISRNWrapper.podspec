require 'json'

package = JSON.parse(File.read(File.join(__dir__, 'package.json')))

Pod::Spec.new do |s|
  s.name         = 'ArcGISRNWrapper'
  s.version      = package['version']
  s.summary      = package['description']
  s.license      = { :type => 'MIT' }
  s.homepage     = package['homepage']
  s.authors      = { 'Clariti' => 'dev@clariti.com' }
  s.source       = { :git => package['repository']['url'], :tag => s.version.to_s }

  s.platforms    = { :ios => '14.0' }
  s.swift_version = '5.9'

  s.source_files = 'ios/**/*.{h,m,mm,swift}'

  s.dependency 'React-Core'

  # ArcGIS Maps SDK is best consumed via Swift Package Manager in the host app.
  # Documented in README. This podspec does not pull ArcGIS automatically.
end

