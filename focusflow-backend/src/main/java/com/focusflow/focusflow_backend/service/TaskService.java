package com.focusflow.focusflow_backend.service;

import com.focusflow.focusflow_backend.dto.TaskRequest;
import com.focusflow.focusflow_backend.dto.TaskResponse;

import java.util.List;

public interface TaskService {

    TaskResponse createTask(TaskRequest request);

    List<TaskResponse> getAllTasks();

    TaskResponse getTaskById(Long id);

    TaskResponse updateTask(Long id, TaskRequest request);

    void deleteTask(Long id);
}
