Pod::Spec.new do |s|
  s.name             = 'office_viewer_engine_convert'
  s.version          = '0.1.0'
  s.summary          = 'FFI plugin for office_viewer_engine_convert (Office Oxide)'
  s.description      = <<-DESC
    Vendors Office Oxide as a universal (arm64 + x86_64) dynamic library so
    Dart FFI can open @rpath/liboffice_oxide.dylib on macOS (legacy
    DOC/XLS/PPT convert).
  DESC
  s.homepage         = 'https://github.com/juzuli/office_viewer'
  s.license          = { :type => 'MIT' }
  s.author           = { 'office_viewer' => 'https://github.com/juzuli/office_viewer' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'FlutterMacOS'
  s.platform = :osx, '10.15'
  s.swift_version = '5.0'

  # Built by tool/fetch_desktop_oxide.sh from the upstream release's
  # native-macos-{aarch64,x86_64} archives (lipo'd, install name
  # @rpath/liboffice_oxide.dylib, ad-hoc signed). Embedded into the app's
  # Frameworks folder by CocoaPods.
  s.vendored_libraries = 'Libraries/liboffice_oxide.dylib'
  s.preserve_paths = 'Libraries/liboffice_oxide.dylib'

  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
end
