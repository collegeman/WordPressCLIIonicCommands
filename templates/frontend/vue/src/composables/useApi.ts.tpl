import { ref } from 'vue';
import { apiGet, apiPost, apiPut, apiDelete, ApiError } from '../services/api';

export function useApi<T>() {
  const data = ref<T | null>(null);
  const loading = ref(false);
  const error = ref<ApiError | null>(null);

  async function get(endpoint: string): Promise<T | null> {
    loading.value = true;
    error.value = null;
    try {
      const result = await apiGet<T>(endpoint);
      data.value = result;
      return result;
    } catch (e) {
      error.value = e as ApiError;
      return null;
    } finally {
      loading.value = false;
    }
  }

  async function post(endpoint: string, payload: unknown): Promise<T | null> {
    loading.value = true;
    error.value = null;
    try {
      const result = await apiPost<T>(endpoint, payload);
      data.value = result;
      return result;
    } catch (e) {
      error.value = e as ApiError;
      return null;
    } finally {
      loading.value = false;
    }
  }

  async function put(endpoint: string, payload: unknown): Promise<T | null> {
    loading.value = true;
    error.value = null;
    try {
      const result = await apiPut<T>(endpoint, payload);
      data.value = result;
      return result;
    } catch (e) {
      error.value = e as ApiError;
      return null;
    } finally {
      loading.value = false;
    }
  }

  async function del(endpoint: string): Promise<T | null> {
    loading.value = true;
    error.value = null;
    try {
      const result = await apiDelete<T>(endpoint);
      data.value = result;
      return result;
    } catch (e) {
      error.value = e as ApiError;
      return null;
    } finally {
      loading.value = false;
    }
  }

  return {
    data,
    loading,
    error,
    get,
    post,
    put,
    del,
  };
}
