using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Web;

namespace PPN.API.Models.Organization
{
    public class SaveSeasonTeamRoster
    {
        [Required]
        public string RosterStatusType { get; set; }
        public int SeasonTeamId { get; set; }
        public bool? Notify { get; set; }
        public string DefaultFormation { get; set; }
        public List<RosterPostion> RosterPositions { get; set; }
        public List<LineUpCardModel> LineUpCards { get; set; }

        [NotMapped]
        public string LineUpCardXML
        {
            get
            {

                var data = "<LINEUP>";
                if (this.LineUpCards != null)
                {
                    foreach (var item in this.LineUpCards)
                    {

                        data += "<PLAYER>" +
                           "<PLAYERID>" + item.PlayerId + "</PLAYERID>" +
                           "<LINEUPNUMBER>" + item.LineUpNumber + "</LINEUPNUMBER>" +
                           "<HITERID>" + item.DesignatedHitterId + "</HITERID>" +
                           "<ISHITTER>" + item.IsDesignatedHitter + "</ISHITTER>" +
                             "<POSITIONID>" + item.PositionId + "</POSITIONID>" +
                           "<ISSUBSTITUTE>" + item.IsSubstitute + "</ISSUBSTITUTE>" +
                            "<POSITIONSERIALNO>" + item.PositionSerialNo + "</POSITIONSERIALNO>" +
                           "</PLAYER>";
                    }
                }
                data += "</LINEUP>";
                return data;


            }
        }
        [NotMapped]
        public string RosterXml
        {
            get
            {
                var data = "<Rosters>";
                if (this.RosterPositions != null)
                {
                    foreach (var item in this.RosterPositions)
                    {
                        data += "<Roster>" +
                                "<Player>" + item.PlayerId + "</Player>" +
                                "<Position>" + item.PositionId + "</Position>" +
                                "<Priority>" + item.PriorityId + "</Priority>" +
                                 "<PositionSerialNo>" + item.PositionSerialNo + "</PositionSerialNo>" +
                                "</Roster>";
                    }
                }
                data += "</Rosters>";
                return data;
            }
        }
    }

    public class LineUpCardModel
    {
        //public int PlayerId { get; set; }
        //public int LineUpNumber { get; set; }
        //public int IsHitter { get; set; }//ISHITTER
        //public int IsSubstitute { get; set; }
        //public int HiterId { get; set; } //HITERID
        public int PlayerId { get; set; }
        public int LineUpNumber { get; set; }
        public bool IsDesignatedHitter { get; set; }
        public int DesignatedHitterId { get; set; }
        public bool IsSubstitute { get; set; }
        public int PositionId { get; set; }
        public int? PositionSerialNo { get; set; }
    }

    public class RosterPostion
    {
        public int PlayerId { get; set; }
        public int PositionId { get; set; }
        public int PriorityId { get; set; }
        public int? PositionSerialNo { get; set; }
    }

    public class GameRosterSaveModel
    {
        [Required]
        public string RosterStatusType { get; set; } //Submit,Save,Cancel,Approve
        public int GameRosterId { get; set; } //EventMetaId
        public int SeasonTeamId { get; set; }
        public string GameRosterName { get; set; } //GameRosterName
        public bool? Notify { get; set; }
        public List<RosterPostion> RosterPositions { get; set; }
        public List<LineUpCardModel> LineUpCards { get; set; }

        public string RosterFormation { get; set; }

        [NotMapped]
        public string LineUpCardXML
        {
            get
            {
                var data = "<LINEUP>";
                if (this.LineUpCards != null)
                {
                    foreach (var item in this.LineUpCards)
                    {
                        data += "<PLAYER>" +
                           "<PLAYERID>" + item.PlayerId + "</PLAYERID>" +
                           "<LINEUPNUMBER>" + item.LineUpNumber + "</LINEUPNUMBER>" +
                           "<HITERID>" + item.DesignatedHitterId + "</HITERID>" +
                           "<ISHITTER>" + item.IsDesignatedHitter + "</ISHITTER>" +
                            "<POSITIONID>" + item.PositionId + "</POSITIONID>" +
                           "<ISSUBSTITUTE>" + item.IsSubstitute + "</ISSUBSTITUTE>" +
                            "<POSITIONSERIALNO>" + item.PositionSerialNo + "</POSITIONSERIALNO>" +
                           "</PLAYER>";
                    }
                }
                data += "</LINEUP>";
                return data;


            }
        }
        [NotMapped]
        public string RosterXml
        {
            get
            {
                var data = "<Rosters>";
                if (this.RosterPositions != null)
                {
                    foreach (var item in this.RosterPositions)
                    {
                        data += "<Roster>" +
                                "<Player>" + item.PlayerId + "</Player>" +
                                "<Position>" + item.PositionId + "</Position>" +
                                "<Priority>" + item.PriorityId + "</Priority>" +
                                  "<PositionSerialNo>" + item.PositionSerialNo + "</PositionSerialNo >" +
                                "</Roster>";
                    }
                }
                data += "</Rosters>";
                return data;
            }
        }
    }

    public class GameRosterApprovalUpdateModel
    {
        [Required]
        public int GameRosterId { get; set; }
        [Required]
        public string RosterStatus { get; set; }
        public string Notes { get; set; }
        public bool? Notify { get; set; }

        public bool IsRosterApproved { get { return this.RosterStatus == "A"; } }
    }
}