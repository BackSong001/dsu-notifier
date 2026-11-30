export function classifyFcmError(status: number, body: { error?: { details?: { '@type'?: string; errorCode?: string }[] } }) {
  const detail = body?.error?.details?.find(item => item['@type'] === 'type.googleapis.com/google.firebase.fcm.v1.FcmError');
  const code = detail?.errorCode ?? `FCM_HTTP_${status}`;
  return { code, invalidToken: code === 'UNREGISTERED', retry: status === 429 || status >= 500 };
}

export function buildFcmMessage(item: {
  fcm_token: string;
  title: string;
  url: string;
  notice_id: string;
  grouped_notifications: boolean;
}) {
  const body = '새 공지사항이 등록되었습니다.';
  const message = {
    token: item.fcm_token,
    data: { title: item.title, body, url: item.url, notice_id: item.notice_id },
    android: { priority: 'HIGH' as const },
  };
  return item.grouped_notifications
    ? message
    : {
        ...message,
        notification: { title: item.title, body },
        android: {
          priority: 'HIGH' as const,
          notification: { channel_id: 'new_notices', tag: item.notice_id },
        },
      };
}
