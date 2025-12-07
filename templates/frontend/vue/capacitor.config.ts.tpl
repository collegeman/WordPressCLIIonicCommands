import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'com.example.{{SLUG}}',
  appName: '{{NAME}}',
  webDir: 'dist',
  server: {
    androidScheme: 'https'
  }
};

export default config;
