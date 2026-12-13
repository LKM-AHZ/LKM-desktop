<template>
  <div class="unavailable">
    <h1>无法打开机器人面板</h1>
    <p>请先登录社区后台，并确认当前账号具有机器人面板权限，再从应用内打开。</p>
    <p class="unavailable__en">
      Unable to open the bot panel. Sign in to the admin console with bot panel
      access, then reopen it from the app.
    </p>
  </div>
</template>

<style scoped>
.unavailable {
  max-width: 32rem;
  margin: 15vh auto;
  padding: 0 1.5rem;
  color: #334155;
  font-family: system-ui, sans-serif;
}

.unavailable h1 {
  margin-bottom: 0.75rem;
  font-size: 1.25rem;
}

.unavailable p {
  line-height: 1.6;
  color: #64748b;
}

.unavailable__en {
  margin-top: 0.5rem;
}
</style>
