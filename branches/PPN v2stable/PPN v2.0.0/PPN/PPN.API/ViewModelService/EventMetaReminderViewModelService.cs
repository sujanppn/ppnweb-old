using System;
using System.Collections.Generic;
using System.Linq;
using PPN.Entities;
using PPN.Service.Scheduler;

namespace PPN.API.ViewModelService
{
    /// <summary>
    /// 
    /// </summary>
    public interface IEventMetaReminderViewModelService
    {
        /// <summary>
        /// 
        /// </summary>
        /// <param name="model"></param>
        /// <returns></returns>
     //   List<int> GetEventInviteesForEventReminderNotification(EventMetaReminderModel model);
        List<EventMetaReminderUserModel> GetEventInviteesForEventReminderNotification(EventMetaReminderModel model);
        /// <summary>
        /// 
        /// </summary>
        /// <param name="eventMetaId"></param>
        void UpdateReminderLog(long eventMetaId);
        /// <summary>
        /// 
        /// </summary>
        /// <returns></returns>
        IEnumerable<EventMetaReminderModel> GetEventListForSendingReminder();
    }
    /// <summary>
    /// 
    /// </summary>
    public  class EventMetaReminderViewModelService : IEventMetaReminderViewModelService
    {
        private readonly ITaskService _taskService;
        private readonly PPNContext _ppnContext;
      //  private readonly IEventTypeService _eventTypeService;


        public EventMetaReminderViewModelService(ITaskService taskService)
        {
            _taskService = taskService;
            _ppnContext = new PPNContext();
        }
        ///// <summary>
        ///// 
        ///// </summary>
        ///// <param name="taskService"></param>
        ///// <param name="eventTypeService"></param>
        //public EventMetaReminderViewModelService(ITaskService taskService, IEventTypeService eventTypeService)
        //{
        //    _taskService = taskService;
        //    _eventTypeService = eventTypeService;
        //}

        #region EventMetaReminder

        public List<EventMetaReminderUserModel> GetEventInviteesForEventReminderNotification(EventMetaReminderModel model)
        {
            return _taskService.GetEventMetaReminderUsers(model.EventMetaId);
        }


        //public List<int> GetEventInviteesForEventReminderNotification(EventMetaReminderModel model)
        //{
        //    var eventReminderUserIds = new List<int>();
        //    //get SignedUp players
        //    var eventAttendees = _taskService.GetEventInviteesForAttendance(Convert.ToInt32(model.EventMetaId), model.OwnerUserId, false, "");

        //    if (eventAttendees != null)
        //    {
        //        var userIds = from t in eventAttendees.EventAttendance
        //                      select t.UserId;

        //        eventReminderUserIds.AddRange(userIds);
        //    }
        //    //For game and tournament event, send notification to approved roster team members only
        //    if (model.IsTeamEvent)
        //    {
        //        string eventTypeName = _ppnContext.EventType.Find(model.EventTypeId).LookUpName;

        //      //  string eventTypeName = _eventTypeService.GetEventTypeLookupNameFromEventTypeId(model.EventTypeId);
        //        if (eventTypeName == "game" || eventTypeName == "tournament")
        //        {
        //            var inviteesListGameRoster = _taskService.GetEventInviteesDetails_GameRoster(model.EventMetaId, 0).ToList();

        //            {

        //                var userIds = from t in inviteesListGameRoster
        //                    select t.UserId;

        //                eventReminderUserIds.AddRange(userIds);
        //            }
        //        }
        //    }
        //    //add the createdUserId as well
        //    eventReminderUserIds.Add(model.OwnerUserId);
        //    //should returnIds
        //    return eventReminderUserIds;

        //}

        public void UpdateReminderLog(long eventMetaId)
        {
            _taskService.ReminderLogUpdate(eventMetaId);
        }

        public IEnumerable<EventMetaReminderModel> GetEventListForSendingReminder()
        {
           return _taskService.GetEventListForReminder();
        }
        #endregion
    }
}