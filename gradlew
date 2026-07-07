#!/bin/sh
APP_NAME="Gradle"
APP_BASE_NAME=`basename "$0"`
APP_HOME="`pwd -P`"
CLASSPATH=$APP_HOME/gradle/wrapper/gradle-wrapper.jar
JAVA_OPTS=""
GRADLE_OPTS=""
MAX_FD="maximum"
warn() { echo "$*"; }
die() { echo "ERROR: $*" >&2; exit 1; }
if [ "$1" = "--stop" ] ; then exit 0; fi
JAVACMD="java"
exec "$JAVACMD" $JAVA_OPTS -classpath "$CLASSPATH" org.gradle.wrapper.GradleWrapperMain "$@"
