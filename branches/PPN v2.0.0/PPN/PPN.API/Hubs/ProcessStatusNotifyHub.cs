using System.Threading.Tasks;
using Microsoft.AspNet.SignalR;

namespace PPN.API.Hubs
{
    //http://www.asp.net/signalr/overview/getting-started/tutorial-getting-started-with-signalr
    public class ProcessStatusNotifyHub : Hub
    {
        public void Send(string name, string message)
        {
            // Call the broadcastMessage method to update clients.
            Clients.All.notify(message);
        }
        public static void Notify(string userName, string msg)
        {
            //string connectionId = _connections.GetConnections(userName).FirstOrDefault();
            //var hubContext = GlobalHost.ConnectionManager.GetHubContext<ProcessStatusNotifyHub>();
            //hubContext.Clients.User(connectionId).notify(msg);
        }
        public override Task OnConnected()
        {
            //string name = Context.User.Identity.Name;
            //_connections.Add(name, Context.ConnectionId);
            return base.OnConnected();
        }
        public override Task OnDisconnected(bool stopCalled)
        {
            //string name = Context.User.Identity.Name;
            //_connections.Remove(name, Context.ConnectionId);
            return base.OnDisconnected(stopCalled);
        }
        public override Task OnReconnected()
        {
            //string name = Context.User.Identity.Name;
            //if (!_connections.GetConnections(name).Contains(Context.ConnectionId))
            //{
            //    _connections.Add(name, Context.ConnectionId);
            //}
            return base.OnReconnected();
        }
    }
}