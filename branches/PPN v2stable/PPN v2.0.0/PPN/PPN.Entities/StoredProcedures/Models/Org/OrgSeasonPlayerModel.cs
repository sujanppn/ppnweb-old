namespace PPN.Entities.StoredProcedures.Models.Org
{
    public class TeamMemberModel
    {
        public int CoachPlayerId { get; set; }
        public int UserId { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string UserEmail { get; set; }
        public string UserType { get; set; }
        public string CoachRole { get; set; }
    }
}
