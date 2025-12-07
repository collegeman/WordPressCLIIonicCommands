<template>
  <ion-page>
    <ion-header>
      <ion-toolbar>
        <ion-title>Settings</ion-title>
      </ion-toolbar>
    </ion-header>
    <ion-content class="ion-padding">
      <ion-list>
        <ion-item>
          <ion-toggle v-model="darkMode" @ionChange="toggleDarkMode">
            Dark Mode
          </ion-toggle>
        </ion-item>
        <ion-item button @click="handleLogout">
          <ion-label color="danger">Log Out</ion-label>
        </ion-item>
      </ion-list>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { ref } from 'vue';
import {
  IonPage,
  IonHeader,
  IonToolbar,
  IonTitle,
  IonContent,
  IonList,
  IonItem,
  IonToggle,
  IonLabel,
} from '@ionic/vue';

const darkMode = ref(document.body.classList.contains('dark'));

function toggleDarkMode() {
  document.body.classList.toggle('dark', darkMode.value);
}

async function handleLogout() {
  try {
    const wpApiUrl = (window as any).WP_API_URL || '/wp-json/';
    const nonce = (window as any).WP_NONCE || '';

    const response = await fetch(`${wpApiUrl}{{PREFIX_LOWER}}/v1/logout`, {
      method: 'POST',
      credentials: 'same-origin',
      headers: {
        'X-WP-Nonce': nonce,
        'Content-Type': 'application/json',
      },
    });

    const data = await response.json();
    if (data.redirect) {
      window.location.href = data.redirect;
    }
  } catch (error) {
    console.error('Logout failed:', error);
  }
}
</script>
