using PPN.Entities;
using PPN.Service.Scheduler;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModelService
{
    public interface ISeasonExpireReminderViewModelService
    {
        List<OrgSeasonExpireReminderModel> GetOrgSeasonExpirationListForReminderNotification();
    }

    public class SeasonExpireReminderViewModelService : ISeasonExpireReminderViewModelService
    {
        private readonly ITaskService _taskService;
        private readonly PPNContext _ppnContext;

        public SeasonExpireReminderViewModelService(ITaskService taskService)
        {
            _taskService = taskService;
            _ppnContext = new PPNContext();
        }

        public List<OrgSeasonExpireReminderModel> GetOrgSeasonExpirationListForReminderNotification()
        {
            return _taskService.GetOrgSeasonExpireListForReminder();
        }
    }
}