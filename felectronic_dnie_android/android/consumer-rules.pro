# The DNIe security provider names its key store and signature classes in
# strings, so R8 cannot see that they are used and removes them.
-keep class es.gob.jmulticard.jse.provider.Dnie** { *; }
