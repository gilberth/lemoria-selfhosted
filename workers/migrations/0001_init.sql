CREATE TABLE memories (
 id TEXT PRIMARY KEY, project_id TEXT NOT NULL, type TEXT NOT NULL CHECK(type IN ('semantic','episodic','procedural','decision')),
 title TEXT NOT NULL, content TEXT NOT NULL, status TEXT NOT NULL CHECK(status IN ('active','proposed','archived','rejected')),
 structured_data TEXT NOT NULL DEFAULT '{}', tags TEXT NOT NULL DEFAULT '[]', source TEXT NOT NULL DEFAULT '{}',
 confidence REAL NOT NULL CHECK(confidence BETWEEN 0 AND 1), importance REAL NOT NULL CHECK(importance BETWEEN 0 AND 1),
 proposal_origin INTEGER NOT NULL DEFAULT 0 CHECK(proposal_origin IN (0,1)),
 version INTEGER NOT NULL DEFAULT 1, created_at TEXT NOT NULL, updated_at TEXT NOT NULL, change_reason TEXT
);
CREATE INDEX memories_project ON memories(project_id,status,updated_at);
CREATE VIRTUAL TABLE memories_fts USING fts5(title,content,tags, tokenize='unicode61 remove_diacritics 2');
CREATE TABLE memory_versions (memory_id TEXT NOT NULL, version INTEGER NOT NULL, snapshot TEXT NOT NULL, change_reason TEXT, created_at TEXT NOT NULL, PRIMARY KEY(memory_id,version));
CREATE TRIGGER memories_insert AFTER INSERT ON memories BEGIN
 INSERT INTO memories_fts(rowid,title,content,tags) VALUES(new.rowid,new.title,new.content,new.tags);
END;
CREATE TRIGGER memories_update AFTER UPDATE ON memories BEGIN
 INSERT INTO memory_versions VALUES(old.id,old.version,json_object('id',old.id,'project_id',old.project_id,'type',old.type,'title',old.title,'content',old.content,'status',old.status,'structured_data',json(old.structured_data),'tags',json(old.tags),'source',json(old.source),'confidence',old.confidence,'importance',old.importance,'version',old.version,'updated_at',old.updated_at),new.change_reason,new.updated_at);
 DELETE FROM memories_fts WHERE rowid=old.rowid;
 INSERT INTO memories_fts(rowid,title,content,tags) VALUES(new.rowid,new.title,new.content,new.tags);
END;
CREATE TABLE relations (id TEXT PRIMARY KEY, project_id TEXT NOT NULL, from_memory_id TEXT NOT NULL REFERENCES memories(id), to_memory_id TEXT NOT NULL REFERENCES memories(id), relation_type TEXT NOT NULL, confidence REAL NOT NULL, created_at TEXT NOT NULL, UNIQUE(project_id,from_memory_id,to_memory_id,relation_type));
CREATE TABLE feedback (id TEXT PRIMARY KEY, project_id TEXT NOT NULL, context_id TEXT NOT NULL, rating TEXT NOT NULL, memory_id TEXT, note TEXT, created_at TEXT NOT NULL);
