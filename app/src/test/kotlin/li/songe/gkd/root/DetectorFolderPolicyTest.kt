package li.songe.gkd.root

import org.junit.Assert.*
import org.junit.Test

class DetectorFolderPolicyTest {
    @Test fun completeReadWithoutEitherAnchorIsReadyWithNoNewExclusions() {
        val entries = listOf(LauncherFolderEntry(1, 439, "example.other"))
        assertArrayEquals(emptyArray<String>(), collectDetectorFolderPackages(listOf(entries)))
    }

    @Test fun missingOrFailedReadIsNotReadyEvenWithAnotherSuccessfulRead() {
        assertNull(collectDetectorFolderPackages(emptyList()))
        assertNull(collectDetectorFolderPackages(listOf(emptyList(), null)))
    }

    @Test fun exactRowLimitIsCompleteButExtraRowIsNot() {
        val entries = List(MAX_LAUNCHER_ROWS) { LauncherFolderEntry(it.toLong(), -100, null) }
        assertArrayEquals(emptyArray<String>(), collectDetectorFolderPackages(listOf(entries)))
        assertNull(collectDetectorFolderPackages(listOf(entries + entries.first())))
    }

    @Test fun completeReadsMergeFolderMembersWithoutMergingFolderIdsAcrossDatabases() {
        val first = listOf(
            LauncherFolderEntry(1, 439, "com.zhenxi.hunter"),
            LauncherFolderEntry(2, 439, "example.detector"),
        )
        val second = listOf(LauncherFolderEntry(1, 439, "example.other"))
        assertArrayEquals(
            arrayOf("com.zhenxi.hunter", "example.detector"),
            collectDetectorFolderPackages(listOf(first, second)),
        )
    }

    @Test fun includesSiblingsNotOtherFolders() {
        val entries = listOf(
            LauncherFolderEntry(1, 439, "com.zhenxi.hunter"),
            LauncherFolderEntry(2, 439, "com.chunqiunativecheck"),
            LauncherFolderEntry(3, 439, "example.newdetector"),
            LauncherFolderEntry(4, 440, "example.other"),
        )
        assertEquals(setOf("com.zhenxi.hunter", "com.chunqiunativecheck", "example.newdetector"), findDetectorFolderPackages(entries))
    }
    @Test fun desktopAnchorDoesNotWhitelistDesktop() {
        assertTrue(findDetectorFolderPackages(listOf(
            LauncherFolderEntry(1, -100, "com.zhenxi.hunter"),
            LauncherFolderEntry(2, -100, "example.other"),
        )).isEmpty())
    }
    @Test fun everyWhitelistAndUnknownScopeDenyHook() {
        assertFalse(canRecoverHiddenNodes("example.app", false, emptySet(), emptySet(), emptySet()))
        assertFalse(canRecoverHiddenNodes("example.app", true, setOf("example.app"), emptySet(), emptySet()))
        assertFalse(canRecoverHiddenNodes("example.app", true, emptySet(), setOf("example.app"), emptySet()))
        assertFalse(canRecoverHiddenNodes("example.app", true, emptySet(), emptySet(), setOf("example.app")))
        assertFalse(canRecoverHiddenNodes("", true, emptySet(), emptySet(), emptySet()))
        assertTrue(canRecoverHiddenNodes("example.app", true, emptySet(), emptySet(), emptySet()))
    }
    @Test fun builtInFolderContainsBothAnchorsAndTwelveMembers() {
        assertEquals(12, detectorFolderSeedPackages.size)
        assertTrue(detectorFolderSeedPackages.containsAll(setOf("com.zhenxi.hunter", "com.chunqiunativecheck")))
    }
}
