using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using PPN.API.Helper;
using PPN.API.ViewModelService;
using Quartz;

namespace PPN.API.Job
{
    /// <summary>
    /// 
    /// </summary>
    [DisallowConcurrentExecution]
    public class EventMetaReminderJob : IJob
    {
        private readonly IEventMetaReminderViewModelService _eventMetaReminderViewModelService;
        private readonly INotificationViewModelService _notificationViewModelService;
        public EventMetaReminderJob(IEventMetaReminderViewModelService service, INotificationViewModelService notificationViewModelService)
        {
            _eventMetaReminderViewModelService = service;
            _notificationViewModelService = notificationViewModelService;
        }

        public void Execute(IJobExecutionContext context)
        {
            var enableEventReminderJob = ConfigurationManager.AppSettings["EnableEventReminderJob"];
            if (enableEventReminderJob != "true")
                return;
            //1. call procedure to bring event lists to send reminder
            //2. loop through each event
            //3. bring attendees
            //4. send notification
            //5. Update eventReminderLog
            var eventMetaForReminders = _eventMetaReminderViewModelService.GetEventListForSendingReminder();

            try
            {
                //LogWriter.WriteLogToFile("EnableEventReminderJobLog.txt", DateTime.UtcNow.ToString());

                if (eventMetaForReminders == null || !eventMetaForReminders.Any())
                    return;
                foreach (var eventmeta in eventMetaForReminders)
                {
                    if (eventmeta.EventStatusName == "Scheduled")
                    {
                        var eventReminderUserIds = _eventMetaReminderViewModelService.GetEventInviteesForEventReminderNotification(eventmeta);
                        if (eventReminderUserIds != null && eventReminderUserIds.Any())
                        {
                            var coachIds = eventReminderUserIds.Where(x => x.UserType == "CO").Where(x => x.BlockPushNotification != true).Select(x => x.UserId).ToList();
                            var playerIds = eventReminderUserIds.Where(x => x.UserType == "PL").Where(x => x.BlockPushNotification != true).Select(x => x.UserId).ToList();
                            if (coachIds.Any())
                                _notificationViewModelService.SendEventReminderNotification(eventmeta, coachIds, "CO");
                            _notificationViewModelService.SendEventReminderNotification(eventmeta, playerIds);
                        }
                        _eventMetaReminderViewModelService.UpdateReminderLog(eventmeta.EventMetaId);
                    }
                    
                }
            }
            catch (Exception ex)
            {
                LogWriter.WriteLogToFile("EnableEventReminderJobLog.txt", " Error:" + ex.Message + ex.StackTrace);
            }

        }

    }

    /// <summary>
    /// 
    /// </summary>
    [DisallowConcurrentExecution]
    public class OrgSeasonExpireReminderJob : IJob
    {
        private readonly ISeasonExpireReminderViewModelService _seasonExpireReminderViewModelService;
        private readonly INotificationViewModelService _notificationViewModelService;
        public OrgSeasonExpireReminderJob(ISeasonExpireReminderViewModelService service, INotificationViewModelService notificationViewModelService)
        {
            _seasonExpireReminderViewModelService = service;
            _notificationViewModelService = notificationViewModelService;
        }

        public void Execute(IJobExecutionContext context)
        {
            var enableEventReminderJob = ConfigurationManager.AppSettings["OrgSeasonExpireReminderJob"];
            if (enableEventReminderJob != "true")
                return;
            var orgSeasonsForReminder = _seasonExpireReminderViewModelService.GetOrgSeasonExpirationListForReminderNotification();
            try
            {
                if (orgSeasonsForReminder == null || !orgSeasonsForReminder.Any())
                    return;
                foreach (var orgSeason in orgSeasonsForReminder)
                {
                    
                    List<int> admindLists = orgSeason.OrgAdminIds.Split(',').Select(int.Parse).ToList();
                    if (admindLists != null && admindLists.Any())
                    {
                        _notificationViewModelService.SendSeasionExpirationReminderNotification(orgSeason, admindLists, "CO");
                    }
                    //_eventMetaReminderViewModelService.UpdateReminderLog(eventmeta.EventMetaId);
                }
            }
            catch (Exception ex)
            {
                LogWriter.WriteLogToFile("EnableEventReminderJobLog.txt", " Error:" + ex.Message + ex.StackTrace);
            }

        }

    }
}