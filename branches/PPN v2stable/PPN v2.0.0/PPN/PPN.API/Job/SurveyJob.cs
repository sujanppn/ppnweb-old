using System.Configuration;
using System.Linq;
using PPN.API.ViewModelService;
using PPN.Service.Survey;
using Quartz;

namespace PPN.API.Job
{
    [DisallowConcurrentExecution]
    public class SurveyReminderTodayJob : IJob
    {

        private readonly ISurveyService _surveyService;
        private readonly INotificationViewModelService _notificationViewModelService;
        public SurveyReminderTodayJob(ISurveyService surveyService, INotificationViewModelService notificationViewModelService)
        {
            _surveyService = surveyService;
            _notificationViewModelService = notificationViewModelService;
        }

        public void Execute(IJobExecutionContext context)
        {
            var surveyReminderTodayJob = ConfigurationManager.AppSettings["SurveyReminderTodayJob"];
            if (surveyReminderTodayJob != "true")
                return;
            var surveyReminderEvents = _surveyService.GetSurveyReminderEvents("Today");
            foreach (var item in surveyReminderEvents)
            {
                var reminderUsers = _surveyService.GetSurveyReminderUsers(item.EventMetaId);
                //Send Today's reminder push notification
                _notificationViewModelService.SendSurveyIncompleteReminderNotification(item, reminderUsers.Select(x => x.UserId).ToList());
                //update SurveyReminderLogUpdate
                _surveyService.SurveyReminderLogUpdate(item.EventMetaId, "Today");
            }
        }
    }

    [DisallowConcurrentExecution]
    public class SurveyReminderYesterdayJob : IJob
    {

        private readonly ISurveyService _surveyService;
        private readonly INotificationViewModelService _notificationViewModelService;
        public SurveyReminderYesterdayJob(ISurveyService surveyService, INotificationViewModelService notificationViewModelService)
        {
            _surveyService = surveyService;
            _notificationViewModelService = notificationViewModelService;
        }
        public void Execute(IJobExecutionContext context)
        {
            var surveyReminderYesterdayJob = ConfigurationManager.AppSettings["SurveyReminderYesterdayJob"];
            if (surveyReminderYesterdayJob != "true")
                return;
            var surveyReminderEvents = _surveyService.GetSurveyReminderEvents("Yesterday");
            foreach (var item in surveyReminderEvents)
            {
                var reminderUsers = _surveyService.GetSurveyReminderUsers(item.EventMetaId);
                //Send Yesterday's reminder push notification
                _notificationViewModelService.SendSurveyIncompleteReminderNotification(item, reminderUsers.Select(x => x.UserId).ToList());
                //update SurveyReminderLogUpdate
                _surveyService.SurveyReminderLogUpdate(item.EventMetaId, "Yesterday");
            }
        }
    }
}