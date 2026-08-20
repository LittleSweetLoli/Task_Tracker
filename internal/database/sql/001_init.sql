CREATE TABLE IF NOT EXISTS users (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, 
    email VARCHAR(320) NOT NULL UNIQUE, 
    password_hash VARCHAR(255) NOT NULL, 
    name VARCHAR(100) NOT NULL,  
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6), 
	
    PRIMARY KEY (id),
    UNIQUE KEY qu_users_email (email)
); 

CREATE TABLE IF NOT EXISTS teams (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL, 
    created_by BIGINT UNSIGNED NOT NULL, 
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
	
    PRIMARY KEY (id),
    
   	CONSTRAINT fk_teams_created_by 
   		FOREIGN KEY (created_by)
   		REFERENCES users (id)
   		ON DELETE RESTRICT
   		ON UPDATE CASCADE,
   		
   	KEY idx_teams_created_by (created_by)
);

CREATE TABLE IF NOT EXISTS team_members (
    team_id BIGINT UNSIGNED NOT NULL, 
    user_id BIGINT UNSIGNED NOT NULL, 
    role ENUM('owner', 'admin', 'member') NOT NULL DEFAULT 'member',
    
    PRIMARY KEY (team_id, user_id),
    
    CONSTRAINT fk_team_members_team 
    	FOREIGN KEY (team_id)
    	REFERENCES teams (id)
    	ON DELETE CASCADE,
    	
	CONSTRAINT fk_team_member_user 
		FOREIGN KEY (user_id)
		REFERENCES users (id)
		ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS tasks (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    team_id BIGINT UNSIGNED NOT NULL,
    title VARCHAR(255) NOT NULL, 
    description TEXT NOT NULL, 
    
    status ENUM(
    	'todo', 
    	'in_progress', 
    	'done', 
    	'cancelled'
    ) NOT NULL DEFAULT 'todo',
    
    created_by BIGINT UNSIGNED NOT NULL,
    assignee_id BIGINT UNSIGNED NULL,
    
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),  
    updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6), 
    closed_at DATETIME(6) NULL,
    
    version BIGINT UNSIGNED NOT NULL DEFAULT 1,
    
    PRIMARY KEY (id),
    
    CONSTRAINT fk_tasks_team 
    	FOREIGN KEY (team_id)
    	REFERENCES teams (id)
    	ON DELETE CASCADE, 
    	
    CONSTRAINT fk_tasks_created_by 
    	FOREIGN KEY (created_by)
    	REFERENCES users (id)
    	ON DELETE RESTRICT, 
    	
    CONSTRAINT fk_tasks_assignee_team_member
    	FOREIGN KEY (team_id, assignee_id)
    	REFERENCES team_members (team_id, user_id)
        ON DELETE RESTRICT

    -- Need to add indexes on (team_id, status), (team_id, assignee_id), (team_id, created_at)
);

CREATE TABLE IF NOT EXISTS task_history (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, 
    task_id BIGINT UNSIGNED NOT NULL, 
    changed_by BIGINT UNSIGNED NOT NULL, 
    changes JSON NOT NULL, 
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
	
    PRIMARY KEY (id),
    
    KEY idx_task_history_task_created (
    	task_id,
    	created_at
    ),
    
    KEY idx_task_history_changed_by (
    	changed_by
    ),
    
    CONSTRAINT fk_tasks_history_task 
    	FOREIGN KEY (task_id)
    	REFERENCES tasks (id)
    	ON DELETE CASCADE,
    	
    CONSTRAINT fk_tasks_history_changed_by 
    	FOREIGN KEY (changed_by)
    	REFERENCES users (id)
    	ON DELETE RESTRICT,
    	
    CONSTRAINT chk_task_history_changes
    	CHECK (JSON_VALID(changes))
);

CREATE TABLE IF NOT EXISTS task_comments (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, 
    task_id BIGINT UNSIGNED NOT NULL, 
    user_id BIGINT UNSIGNED NOT NULL, 
    content TEXT NOT NULL, 
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    
    PRIMARY KEY (id), 
    
    KEY idx_task_comments_task_created (
   		task_id,
   		created_at
    ),
    
    KEY idx_task_comments_user (
    	user_id
    ),
	
    CONSTRAINT fk_task_comments_task 
    	FOREIGN KEY (task_id)
    	REFERENCES tasks (id)
    	ON DELETE CASCADE, 
    	
    CONSTRAINT fk_tasks_comments_user
    	FOREIGN KEY (user_id)
    	REFERENCES users (id)
    	ON DELETE RESTRICT
);