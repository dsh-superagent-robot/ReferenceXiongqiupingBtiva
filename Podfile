platform :ios, '16.0'

use_frameworks! :linkage => :static

target 'ReferenceXiongqiupingBtiva' do
  pod 'GoogleMLKit/Translate', '8.0.0'
  pod 'GoogleMLKit/TextRecognition', '8.0.0'
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '16.0'
      config.build_settings['TARGETED_DEVICE_FAMILY'] = '1'
    end
  end
end
