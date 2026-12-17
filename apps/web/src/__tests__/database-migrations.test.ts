import fs from "fs";
import path from "path";
import { describe, expect, it } from "vitest";

describe("Database production safety migrations", () => {
  const migrationsDir = path.join(process.cwd(), "../../supabase/migrations");

  it("enforces group capacity at the database boundary", () => {
    const migrationSql = fs
      .readdirSync(migrationsDir)
      .filter((file) => file.endsWith(".sql"))
      .map((file) => fs.readFileSync(path.join(migrationsDir, file), "utf8"))
      .join("\n");

    expect(migrationSql).toContain("prevent_group_capacity_overflow");
    expect(migrationSql).toContain("trg_prevent_group_capacity_overflow");
    expect(migrationSql).toContain("for update");
    expect(migrationSql).toContain("group_capacity_exceeded");
  });

  it("keeps the install chain structural and the optional seed empty", () => {
    const migrationSql = fs.readdirSync(migrationsDir).filter(file => file.endsWith(".sql"))
      .map(file => fs.readFileSync(path.join(migrationsDir, file), "utf8")).join("\n");
    expect(migrationSql).not.toMatch(/insert into public\.organizations/i);
    expect(fs.readFileSync(path.join(migrationsDir, "../seed.sql"), "utf8")).not.toMatch(/insert into/i);
  });

  it("adds CRM archive/delete controls and an audit log without destructive schema changes", () => {
    const migrationName = "20260707000001_crm_archive_delete_controls.sql";
    const migration = fs.readFileSync(path.join(migrationsDir, migrationName), "utf8");

    expect(migration).toContain("create table if not exists public.crm_audit_log");
    expect(migration).toContain("archived_at timestamptz");
    expect(migration).toContain("archived_by uuid references auth.users(id)");
    expect(migration).toContain("alter table public.groups");
    expect(migration).toContain("alter table public.branches");
    expect(migration).toContain("alter table public.course_tariffs");
    expect(migration.toLowerCase()).toContain("enable row level security");
    expect(migration.toLowerCase()).not.toContain("drop table");
    expect(migration.toLowerCase()).not.toContain("drop column");
  });
});
