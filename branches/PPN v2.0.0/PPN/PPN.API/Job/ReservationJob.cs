using System;
using System.Configuration;
using PPN.API.Helper;
using PPN.API.ViewModelService;
using PPN.Service.Reservation;
using Quartz;
using Elmah;

namespace PPN.API.Job
{
    [DisallowConcurrentExecution]
    public class ReservationConfirmationReminderJob : IJob
    {
        private readonly INotificationViewModelService _notificationViewModelService;
        private readonly IReservationService _reservationService;
        private readonly IAutoPaymentViewModelService _autoPaymentViewModelService;

        public ReservationConfirmationReminderJob(
            INotificationViewModelService notificationViewModelService, 
            IAutoPaymentViewModelService autoPaymentViewModelService,
            IReservationService reservationService)
        {
            _notificationViewModelService = notificationViewModelService;
            _reservationService = reservationService;
            _autoPaymentViewModelService = autoPaymentViewModelService;
        }
        public void Execute(IJobExecutionContext context)
        {
            const string filePath = "reservationLog.txt";
            try
            {
                var customText = string.Empty;
                var resCsv = string.Empty;

                var reservationConfirmationJob = ConfigurationManager.AppSettings["EnableReservationJob"];
                if (reservationConfirmationJob != "true")
                    return;

                var reservationReminders = _reservationService.GetReservationConfirmation26HrDetail();
                if (reservationReminders.Count > 0)
                {
                    foreach (var item in reservationReminders)
                    {
                        if (!string.IsNullOrEmpty(resCsv))
                        {
                            resCsv += string.Format(", {0}", item.ReservationId);
                        }
                        else
                        {
                            resCsv = string.Format("{0}", item.ReservationId);
                        }

                        _autoPaymentViewModelService.ReservationConfirmation26Hr(item);
                        //_notificationViewModelService.SendReservationConfirmationNotification(item);
                        //_reservationService.ReservationNotificationDateUpdate(item.ReservationId);
                    }
                }
                customText = string.Format("Reservation Job (26 hr) started on {0} for Reservations: {1} ", DateTime.UtcNow, resCsv);
                LogWriter.WriteLogToFile(filePath, customText);
            }
            catch (Exception ex)
            {
                LogWriter.WriteLogToFile(filePath, ex.StackTrace);
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }
    }


    [DisallowConcurrentExecution]
    public class ReservationPaymentJob : IJob
    {
        private readonly IReservationService _reservationService;
        private readonly IAutoPaymentViewModelService _autoPaymentViewModelService;
        public ReservationPaymentJob(IAutoPaymentViewModelService autoPaymentViewModelService,
            IReservationService reservationService)
        {
            _autoPaymentViewModelService = autoPaymentViewModelService;
            _reservationService = reservationService;
        }

        public void Execute(IJobExecutionContext context)
        {
            const string filePath = "reservationLog.txt";
            try
            {
                var resCsv = string.Empty;
                var reservationPayJob = ConfigurationManager.AppSettings["EnableReservationJob"];
                if (reservationPayJob != "true")
                    return;

                var reservationReminders = _reservationService.GetDetailsForReservationPayment("ReservationPaymentConfirmation");
                if (reservationReminders.Count > 0)
                {
                    foreach (var item in reservationReminders)
                    {
                        if (!string.IsNullOrEmpty(resCsv))
                        {
                            resCsv += string.Format(", {0}", item.ReservationId);
                        }
                        else
                        {
                            resCsv = string.Format("{0}", item.ReservationId);
                        }
                        _autoPaymentViewModelService.ReservationAutoPay(item);
                    }
                }

                var customText = string.Format("Reservation Job (24 hr) started on {0} for Reservations: {1}", DateTime.UtcNow, resCsv);
                LogWriter.WriteLogToFile(filePath, customText);
            }
            catch (Exception ex)
            {
                LogWriter.WriteLogToFile(filePath, ex.StackTrace);
                ErrorSignal.FromCurrentContext().Raise(ex);
            }
        }
    }
}