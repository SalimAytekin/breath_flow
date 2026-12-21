# Impeccable – kurulum kaydı

- Kaynak: https://github.com/pbakaus/impeccable
- Commit: cd6468b3fa292d0c1625ebf275e0221d14858b77 (2026-12-21, "Merge pull request #2262 … critique-measure-align-v2")
- Skill sürümü: 4.13.16 (SKILL.md / package.json)
- Motor sürümü (ENGINE_VERSION / scripts/VERSION): 0.1.51
- Yöntem: README "Manual copy, no Node required" – yalnız `.claude/skills/impeccable` kopyalandı.
- Kurulum tarihi: 2026-12-21
- Bilinçli olarak KURULMAYANLAR:
  - `.claude/settings.json` (SessionStart / PostToolUse / Stop design hook'ları)
  - `.claude/agents/impeccable-*.md` (alt ajanlar; skill `reference/degraded/` ile satır içi çalışır)
  - Motor ikilisi (`impeccable-windows-x64.exe`): indirilmedi, çalıştırılmadı. Launcher ilk çalıştırmada
    GitHub releases'tan `%USERPROFILE%\.impeccable\bin\` altına indirir; onaysız çalıştırılmayacak.
- Kaldırma: `.claude/skills/impeccable` klasörünü silmek yeterli (ve oluşturulduysa PRODUCT.md).
