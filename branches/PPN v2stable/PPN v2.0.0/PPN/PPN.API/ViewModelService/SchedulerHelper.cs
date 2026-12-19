using Elmah;
using PPN.Entities.StoredProcedures.Models.Scheduler;
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModelService
{
    public static class SchedulerHelper
    {

        public static List<RecurringEventDates> ParseRRule(string rRule, DateTime dtStart, DateTime dtEnd)
        {
            var returnDates = new List<RecurringEventDates>();
            var rruleElems = new Dictionary<string, string>();
            var elements = rRule.Split(';');
            for (var i = 0; i < elements.Length; i++)
            {
                string[] tmp = elements[i].Split('=');
                rruleElems.Add(tmp[0], tmp[1]);
            }

            switch (rruleElems["FREQ"].ToLower())
            {
                case "daily":
                    try
                    {
                        var untilDate = new DateTime();
                        DateTime.TryParseExact(rruleElems["UNTIL"], "yyyyMMddTHHmmssZ", CultureInfo.InvariantCulture, DateTimeStyles.None, out untilDate); 
                        var interval = "1";
                        if(!rruleElems.TryGetValue("INTERVAL", out interval))
                        {
                            interval = "1";
                        }
                        var dateDifference = untilDate.Subtract(dtStart);
                        var isExactlyDivisible = (dateDifference.Days * 24 + dateDifference.Hours) % (int.Parse(interval) * 24) == 0;
                        int dtSpan = untilDate.Subtract(dtStart).Days / int.Parse(interval);

                        if (!isExactlyDivisible)
                        {
                            dtSpan += 1;
                        }

                        for (int i = 0; i < dtSpan; i++)
                        {
                            returnDates.Add(new RecurringEventDates()
                            {
                                StartDate = dtStart.AddDays(double.Parse(interval) * i),
                                EndDate = dtEnd.AddDays(double.Parse(interval) * i)
                            });
                        }
                    }
                    catch (Exception ex)
                    {
                        ErrorSignal.FromCurrentContext().Raise(ex);
                    }
                    break;
                case "weekly":
                    try
                    {
                        string[] byDays = rruleElems["BYDAY"].Split(',');

                        if (!byDays.Any())
                        {
                            byDays = new string[] { dtStart.DayOfWeek.ToString().Substring(0, 2).ToUpper() };
                        }

                        var untilDate = new DateTime();
                        DateTime.TryParseExact(rruleElems["UNTIL"], "yyyyMMddTHHmmssZ", new CultureInfo("en-US"), DateTimeStyles.None, out untilDate);
                        var interval = "1";
                        if(!rruleElems.TryGetValue("INTERVAL", out interval))
                        {
                            interval = "1";
                        }
                        var t = dtEnd - dtStart;
                        var isfirst = true;
                        var runningDate = dtStart;
                        while (runningDate <= untilDate)
                        {
                            var innerRunningDate = runningDate;
                            for (var i = 0; i < 7; i++)
                            {
                                var dayofweek = innerRunningDate.DayOfWeek.ToString().Substring(0, 2).ToUpper();
                                if (byDays.ToList().IndexOf(dayofweek) > -1)
                                {
                                    returnDates.Add(new RecurringEventDates()
                                    {
                                        StartDate = innerRunningDate,
                                        EndDate = innerRunningDate.Add(t)
                                    });
                                }
                                innerRunningDate = innerRunningDate.AddDays(1);
                                //if (isfirst&& dayofweek == "SA" )
                                //{
                                //    runningDate = runningDate.AddDays(i - 7);//(-(7-i))
                                //    isfirst = false;
                                //    //// goto Outer;
                                //    i = 7;
                                //}
                            }
                            //Outer:
                            //{}
                             runningDate = runningDate.AddDays(7 * int.Parse(interval));
                            
                        }
                    }
                    catch (Exception ex)
                    {
                        ErrorSignal.FromCurrentContext().Raise(ex);
                    }
                    break;
                default:
                    break;
            }

            return returnDates;
        }

    }
}