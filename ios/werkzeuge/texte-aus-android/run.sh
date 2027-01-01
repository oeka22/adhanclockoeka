cd /tmp/kt/src; unset JAVA_TOOL_OPTIONS _JAVA_OPTIONS
CP=$(ls /tmp/kt/lib/*.jar | tr '\n' ':')
java -cp "$CP" org.jetbrains.kotlin.cli.jvm.K2JVMCompiler -nowarn -no-stdlib -no-reflect -cp /tmp/kt/lib/kotlin-stdlib-2.1.21.jar -d /tmp/kt/out *.kt stub/*.kt 2>&1 | grep -v "^warning" | head -30
java -cp "/tmp/kt/out:/tmp/kt/lib/kotlin-stdlib-2.1.21.jar" com.oeka.adhanclock.GenKt /tmp/kt/gen 2>&1 | head -c 4000; ls -la /tmp/kt/gen
