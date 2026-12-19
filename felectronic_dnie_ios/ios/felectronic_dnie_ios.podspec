require 'digest'
require 'fileutils'
require 'tmpdir'

# For apps that still use CocoaPods: Package.swift is what Flutter builds by
# default, and takes the same runtime from the same release.
#
# The j2objc runtime is 270 MB, too large for pub.dev, so it is fetched from
# a GitHub release the first time CocoaPods reads this spec, and checked
# against a pinned SHA-256 before anything is extracted. Flutter installs
# plugin pods from a local path, where `prepare_command` never runs, so this
# has to happen here. FELECTRONIC_JRE_URL points it at a mirror.
jre_version = '3.0.0'
jre_sha256 = 'b7c829a683c3ecd82d8f1a719491dd2b45f63b701c9dc62296f5961f2482f0d4'
jre_url = ENV.fetch(
  'FELECTRONIC_JRE_URL',
  'https://github.com/Crdzbird/spanishgov_toolkits/releases/download/' \
  "j2objc-jre-#{jre_version}/JRE.xcframework-#{jre_version}.zip"
)

ensure_jre_runtime = lambda do |frameworks_dir|
  return if File.exist?(File.join(frameworks_dir, 'JRE.xcframework', 'Info.plist'))

  Dir.mktmpdir('felectronic-jre') do |work|
    archive = File.join(work, 'jre.zip')
    unless system('curl', '-fsSL', '--retry', '3', '-o', archive, jre_url)
      raise "felectronic_dnie_ios: could not download the j2objc runtime from #{jre_url}"
    end
    actual = Digest::SHA256.file(archive).hexdigest
    unless actual == jre_sha256
      raise "felectronic_dnie_ios: the j2objc runtime at #{jre_url} has SHA-256 " \
            "#{actual}, expected #{jre_sha256}; refusing to use it"
    end
    staged = File.join(work, 'staged')
    unless system('ditto', '-x', '-k', archive, staged)
      raise 'felectronic_dnie_ios: could not extract the j2objc runtime'
    end
    FileUtils.mkdir_p(frameworks_dir)
    FileUtils.mv(File.join(staged, 'JRE.xcframework'), frameworks_dir)
    FileUtils.cp(File.join(staged, 'J2OBJC_LICENSE'), frameworks_dir)
  end
end

ensure_jre_runtime.call(File.join(__dir__, 'Frameworks'))

Pod::Spec.new do |s|
  s.name             = 'felectronic_dnie_ios'
  s.version          = '3.0.0'
  s.summary          = 'iOS implementation of the felectronic_dnie plugin.'
  s.description      = <<-DESC
iOS implementation for reading and signing with Spanish electronic DNIe
(Documento Nacional de Identidad electrónico) via NFC.
                       DESC
  s.homepage         = 'https://github.com/Crdzbird/spanishgov_toolkits'
  s.license          = { :type => 'MIT', :file => '../LICENSE' }
  s.author           = { 'crdzbird' => 'luisalfonsocb83@gmail.com' }
  s.source           = { :path => '.' }

  # Package.swift builds the same sources as two targets. Here they share one,
  # and the two headers Swift needs are the only ones in the framework.
  #
  # The 2,880 headers of the transpiled code stay out of every build phase.
  # Copied flat, 82 of them collide by name; copied with their directories,
  # they deadlocked the build. The compiler finds them through
  # HEADER_SEARCH_PATHS instead.
  headers = 'felectronic_dnie_ios/Sources/felectronic_dnie_jmulticard/include/*.h'
  s.source_files = 'felectronic_dnie_ios/Sources/**/*.{swift,m}', headers
  s.public_header_files = headers
  s.preserve_paths = 'felectronic_dnie_ios/Sources/**/*.h', 'Frameworks/**/*'

  # j2objc writes manual retain and release, which ARC forbids.
  s.compiler_flags = '-fno-objc-arc'

  # ---------------------------------------------------------------------
  # j2objc JRE runtime
  # ---------------------------------------------------------------------
  #
  # The 1,305 transpiled sources under jmulticard-objc/ are j2objc output, and
  # j2objc emits code against a runtime it does not generate: IOSClass_*,
  # IOSArray_*, and the whole emulated JRE (JavaMathBigInteger, JavaUtilHashtable,
  # JavaSecuritySecureRandom and ~195 more). Without it the pod compiles and
  # then fails to link.
  #
  # JRE.xcframework is that runtime, built from j2objc at tag 3.0.0. The version
  # is not a guess: diffing the vendored J2ObjC_common.h against upstream tags
  # gives 30 changed lines for 3.0.0 versus 52-75 for 2.6-3.1, and all 30 are
  # cosmetic (macro formatting, `(void)` vs `()`). Same macros, same symbols.
  #
  # To rebuild (see Tools/build_jre_emul.sh for the script):
  #   JDK 11 exactly. The translator crashes on 17 with a NullPointerException
  #   from javac internals it was not written against, and JAVA_HOME must be the
  #   real JDK home -- Homebrew's opt/openjdk@11 symlink lacks lib/jrt-fs.jar.
  #
  # The runtime is linked once, into the app. As a static framework this pod
  # has no link step of its own, whatever linkage the Podfile asks for. Linked
  # into both, as it used to be, it doubled in size and raced CocoaPods' copy of
  # the xcframework, so the first clean build failed with "Library 'jre_emul'
  # not found".
  #
  # For the same reason it is not in `vendored_frameworks`: that would add the
  # copy, and a second reference to the same archive.
  s.static_framework = true

  # iconv: the emulated JRE's charset conversion calls iconv_open/iconvctl.
  # z and icucore are j2objc's other documented system dependencies.
  s.libraries        = 'z', 'icucore', 'iconv'

  # The whole runtime is loaded, because it finds some of its own classes by
  # name: charsets and security providers among them. The slice is chosen by SDK,
  # since device and simulator are both arm64 and cannot be merged with lipo.
  # PODS_ROOT is defined for the app target; PODS_TARGET_SRCROOT is not.
  s.user_target_xcconfig = {
    'OTHER_LDFLAGS[sdk=iphoneos*]' =>
      '$(inherited) -force_load "$(PODS_ROOT)/../.symlinks/plugins/felectronic_dnie_ios/ios/Frameworks/JRE.xcframework/ios-arm64/libjre_emul.a"',
    'OTHER_LDFLAGS[sdk=iphonesimulator*]' =>
      '$(inherited) -force_load "$(PODS_ROOT)/../.symlinks/plugins/felectronic_dnie_ios/ios/Frameworks/JRE.xcframework/ios-arm64_x86_64-simulator/libjre_emul.a"',
  }

  s.dependency 'Flutter'
  s.platform         = :ios, '15.0'

  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386',
    'GCC_PREPROCESSOR_DEFINITIONS' => '$(inherited) J2OBJC=1',
    # Include roots only: NEVER recursive (`/**`).
    #
    # The transpiled sources include path-style against these roots
    # (`#include "java/lang/Boolean.h"`, `#include "es/gob/jmulticard/..."`).
    #
    # A recursive search path is actively dangerous here. It puts
    # `j2objc/java/lang/` on the include path, and that directory contains
    # Math.h, Time.h, Error.h, Character.h, System.h and Thread.h. macOS has a
    # case-insensitive filesystem, so the SDK's own `#include <math.h>` (from
    # tgmath.h) resolved to Java's Math.h and every system module
    # (Darwin, CoreFoundation, Foundation, UIKit) failed to build.
    #
    # Rooted non-recursively there is no shadowing: Java's Math.h is only
    # reachable as "java/lang/Math.h", never as "math.h".
    'HEADER_SEARCH_PATHS' => [
      '$(inherited)',
      '"$(PODS_TARGET_SRCROOT)/felectronic_dnie_ios/Sources/felectronic_dnie_jmulticard/include"',
      '"$(PODS_TARGET_SRCROOT)/felectronic_dnie_ios/Sources/felectronic_dnie_jmulticard/j2objc"',
      '"$(PODS_TARGET_SRCROOT)/felectronic_dnie_ios/Sources/felectronic_dnie_jmulticard/jmulticard-objc"',
      '"$(PODS_TARGET_SRCROOT)/felectronic_dnie_ios/Sources/felectronic_dnie_jmulticard/jmulticard-objc/afirma"',
    ].join(' '),
  }
  s.swift_version    = '5.0'
end
