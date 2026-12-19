using PPN.API.Models.Kendoui;
using PPN.Entities.StoredProcedures.Models.Scheduler;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;

namespace PPN.API.Providers
{
    public interface IRecurrenceParseProvider
    {
        IEnumerable<DateTime> GetOccurrenceStartDates(DateTime startDate, DateTime endDate, string recExpression);
        IEnumerable<RecurringEventDates> GetOccurrenceDates(DateTime startDate, DateTime endDate, string recExpression);
        DateTime MergeDateAndTime(DateTime date, DateTime time); 
        DateTime? GetEndDateOfLastOccurrence(DateTime startDate, DateTime endDate, string recExpression);
        string GetOccurrenceSummery(DateTime startDate, DateTime endDate, string recExpression);
    }
    public class RecurrenceParseProvider : IRecurrenceParseProvider
    {
        public DateTime MergeDateAndTime(DateTime date, DateTime time)
        {
            return new DateTime(date.Year, date.Month, date.Day, time.Hour, time.Minute, 0);
        }
        public string GetOccurrenceSummery(DateTime startDate, DateTime endDate, string recExpression)
        {

            var sp = new StringBuilder();
            var rrule = string.Format("DTSTART:{0:yyyyMMddTHHmmssZ}\r\nDTEND:{1:yyyyMMddTHHmmssZ}\r\nRRULE:{2}", startDate, endDate, recExpression);
            try
            {
                RecurrenceRule recRule = null;
                var b = RecurrenceRule.TryParse(rrule, out recRule);
                if (recRule == null)
                {
                    Elmah.ErrorSignal.FromCurrentContext().Raise(new Exception("PARSE ERROR: " + recExpression));
                    return string.Empty;
                }
                if (recRule.Pattern.Frequency == RecurrenceFrequency.Daily)
                {
                    if(recRule.Pattern.Interval>1)
                    {
                        sp.Append( "Every " +recRule.Pattern.Interval+ " days");
                    }
                    else
                    {
                        sp.Append( recRule.Pattern.Frequency );
                    }
                    sp.Append(recRule.Range.MaxOccurrences > 1 && recRule.Range.MaxOccurrences != 2147483647 ? "_" + recRule.Range.MaxOccurrences + " times" : "");
                }
                else if (recRule.Pattern.Frequency == RecurrenceFrequency.Weekly)
                {
                    if(recRule.Pattern.Interval>1)
                    {
                        sp.Append( "Every " +recRule.Pattern.Interval+ " weeks" + " on " +recRule.Pattern.DaysOfWeekMask);
                    }
                    else
                    {
                        sp.Append( recRule.Pattern.Frequency + " on " +recRule.Pattern.DaysOfWeekMask );
                    }
                    sp.Append(recRule.Range.MaxOccurrences > 1 && recRule.Range.MaxOccurrences != 2147483647 ? "_" + recRule.Range.MaxOccurrences + " times" : "");
                }

                else if (recRule.Pattern.Frequency == RecurrenceFrequency.Monthly)
                {
                    if (recRule.Pattern.Interval > 1)
                    {
                        if (recRule.Pattern.DayOfMonth > 0)
                        {
                            sp.Append("Every " + recRule.Pattern.Interval + " months" + " on day " + recRule.Pattern.DayOfMonth.ToString());
                        }
                        else
                        {
                            var temp = string.Empty;
                            switch (recRule.Pattern.DayOrdinal)
                            {
                                case 1:
                                    sp.Append("Every " + recRule.Pattern.Interval + " months" + " on first " + recRule.Pattern.DaysOfWeekMask.ToString());
                                    break;
                                case 2:
                                    sp.Append("Every " + recRule.Pattern.Interval + " months" + " on second " + recRule.Pattern.DaysOfWeekMask.ToString());
                                    break;
                                case 3:
                                    sp.Append("Every " + recRule.Pattern.Interval + " months" + " on third " + recRule.Pattern.DaysOfWeekMask.ToString());
                                    break;
                                case 4:
                                    sp.Append("Every " + recRule.Pattern.Interval + " months" + " on fourth " + recRule.Pattern.DaysOfWeekMask.ToString());
                                    break;
                                case 5:
                                    sp.Append("Every " + recRule.Pattern.Interval + " months" + " on last " + recRule.Pattern.DaysOfWeekMask.ToString());
                                    break;
                            }
                        }
                    }
                    else
                    {
                        //sp.Append(recRule.Pattern.Frequency + " on " + recRule.Pattern.DaysOfWeekMask);
                        if (recRule.Pattern.DayOfMonth > 0)
                        {
                            sp.Append(recRule.Pattern.Frequency + " on day " + recRule.Pattern.DayOfMonth.ToString());
                        }
                        else
                        {
                            var temp = string.Empty;
                            switch (recRule.Pattern.DayOrdinal)
                            {
                                case 1:
                                    sp.Append(recRule.Pattern.Frequency + " on first " + recRule.Pattern.DaysOfWeekMask.ToString());
                                    break;
                                case 2:
                                    sp.Append(recRule.Pattern.Frequency +" on second " + recRule.Pattern.DaysOfWeekMask.ToString());
                                    break;
                                case 3:
                                    sp.Append(recRule.Pattern.Frequency + " on third " + recRule.Pattern.DaysOfWeekMask.ToString());
                                    break;
                                case 4:
                                    sp.Append(recRule.Pattern.Frequency + " on fourth " + recRule.Pattern.DaysOfWeekMask.ToString());
                                    break;
                                case 5:
                                    sp.Append(recRule.Pattern.Frequency + " on last " + recRule.Pattern.DaysOfWeekMask.ToString());
                                    break;
                            }
                        }
                    }
                    sp.Append(recRule.Range.MaxOccurrences > 1 && recRule.Range.MaxOccurrences != 2147483647 ? "_" + recRule.Range.MaxOccurrences + " times" : "");
                }
                else
                {
                    if (recRule.Pattern.Interval > 1)
                    {
                        if (recRule.Pattern.DayOfMonth > 0)
                        {
                            sp.Append("Every " + recRule.Pattern.Interval + " years" + " on day " + recRule.Pattern.DayOfMonth.ToString() + " of " + recRule.Pattern.Month);
                        }
                        else
                        {
                            var temp = string.Empty;
                            switch (recRule.Pattern.DayOrdinal)
                            {
                                case 1:
                                    sp.Append("Every " + recRule.Pattern.Interval + " years" + " on first " + recRule.Pattern.DaysOfWeekMask.ToString() + " of " + recRule.Pattern.Month);
                                    break;
                                case 2:
                                    sp.Append("Every " + recRule.Pattern.Interval + " years" + " on second " + recRule.Pattern.DaysOfWeekMask.ToString() + " of " + recRule.Pattern.Month);
                                    break;
                                case 3:
                                    sp.Append("Every " + recRule.Pattern.Interval + " years" + " on third " + recRule.Pattern.DaysOfWeekMask.ToString() + " of " + recRule.Pattern.Month);
                                    break;
                                case 4:
                                    sp.Append("Every " + recRule.Pattern.Interval + " years" + " on fourth " + recRule.Pattern.DaysOfWeekMask.ToString() + " of " + recRule.Pattern.Month);
                                    break;
                                case 5:
                                    sp.Append("Every " + recRule.Pattern.Interval + " years" + " on last " + recRule.Pattern.DaysOfWeekMask.ToString() + " of " + recRule.Pattern.Month);
                                    break;
                            }
                        }
                    }
                    else
                    {

                        if (recRule.Pattern.DayOfMonth > 0)
                        {
                            sp.Append(recRule.Pattern.Frequency + " on day " + recRule.Pattern.DayOfMonth.ToString() + " of " + recRule.Pattern.Month);
                        }
                        else
                        {
                            var temp = string.Empty;
                            switch (recRule.Pattern.DayOrdinal)
                            {
                                case 1:
                                    sp.Append(recRule.Pattern.Frequency + " on first " + recRule.Pattern.DaysOfWeekMask.ToString() + " of " + recRule.Pattern.Month);
                                    break;
                                case 2:
                                    sp.Append(recRule.Pattern.Frequency + " on second " + recRule.Pattern.DaysOfWeekMask.ToString() + " of " + recRule.Pattern.Month);
                                    break;
                                case 3:
                                    sp.Append(recRule.Pattern.Frequency + " on third " + recRule.Pattern.DaysOfWeekMask.ToString() + " of " + recRule.Pattern.Month);
                                    break;
                                case 4:
                                    sp.Append(recRule.Pattern.Frequency + " on fourth " + recRule.Pattern.DaysOfWeekMask.ToString() + " of " + recRule.Pattern.Month);
                                    break;
                                case 5:
                                    sp.Append(recRule.Pattern.Frequency + " on last " + recRule.Pattern.DaysOfWeekMask.ToString() + " of " + recRule.Pattern.Month);
                                    break;
                            }
                        }
                    }
                    sp.Append(recRule.Range.MaxOccurrences > 1 && recRule.Range.MaxOccurrences != 2147483647 ? "_" + recRule.Range.MaxOccurrences + " times" : "");
                }
                //Weekly on Sunday, Monday, Tuesday, Wednesday, Thursday, Friday, 5 times
                return sp.ToString();
            }
            catch (Exception)
            {
                Elmah.ErrorSignal.FromCurrentContext().Raise(new Exception("PARSE ERROR: " + recExpression));
                return string.Empty;
            }

        }
        public IEnumerable<DateTime> GetOccurrenceStartDates(DateTime startDate, DateTime endDate, string recExpression)
        {
            var rrule = string.Format("DTSTART:{0:yyyyMMddTHHmmssZ}\r\nDTEND:{1:yyyyMMddTHHmmssZ}\r\nRRULE:{2}", startDate, endDate, recExpression);
            try
            {
                RecurrenceRule recRule = null;
                var b = RecurrenceRule.TryParse(rrule, out recRule);
                if (recRule == null)
                {
                    Elmah.ErrorSignal.FromCurrentContext().Raise(new Exception("PARSE ERROR: " + recExpression));
                }

                return recRule.Occurrences;

            }
            catch (Exception)
            {
                Elmah.ErrorSignal.FromCurrentContext().Raise(new Exception("PARSE ERROR: " + recExpression));
                return new List<DateTime>();
            }
        }
        public IEnumerable<RecurringEventDates> GetOccurrenceDates(DateTime startDate, DateTime endDate, string recExpression)
        {
            var rrule = string.Format("DTSTART:{0:yyyyMMddTHHmmssZ}\r\nDTEND:{1:yyyyMMddTHHmmssZ}\r\nRRULE:{2}", startDate, endDate, recExpression);
            try
            {
                RecurrenceRule recRule = null;
                var b = RecurrenceRule.TryParse(rrule, out recRule);

                if (recRule == null)
                {
                    Elmah.ErrorSignal.FromCurrentContext().Raise(new Exception("PARSE ERROR: " + recExpression));
                }
                var temp = recRule.Pattern.Frequency;
                var eventDuration = recRule.Range.EventDuration;
                return recRule.Occurrences.Select(x => new RecurringEventDates() { StartDate = x, EndDate = x + eventDuration });

            }
            catch (Exception)
            {
                Elmah.ErrorSignal.FromCurrentContext().Raise(new Exception("PARSE ERROR: " + recExpression));
                return new List<RecurringEventDates>();
            }
        }

        public DateTime? GetEndDateOfLastOccurrence(DateTime startDate, DateTime endDate, string recRule)
        {
            var occurrences = this.GetOccurrenceDates(startDate, endDate, recRule);
            if (occurrences.Any())
            {
                return occurrences.Last().EndDate;
            }
            return null;
        }

    }
}