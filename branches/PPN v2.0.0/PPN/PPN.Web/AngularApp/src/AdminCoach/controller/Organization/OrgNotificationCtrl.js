
(function (module) {

    module.controller('OrgNotificationCtrl', ['$scope', 'API', function ($scope, API) {
        
        $scope._notification = {
            OrganizationId: '',
            NotificationSettings: [],

        };
        var _OrgId;
        if (localStorage._OrgId.length > 0 && localStorage._OrgId != undefined) {
            _OrgId = localStorage._OrgId;
        }

        var GetNotificationSettingList = function () {
            API.get('/OrgSettings/GetNotifSettings/' + _OrgId).then(function (data) {
                $scope.NotificationSettingList = data;
            });
        };

        GetNotificationSettingList();

        $scope.saveNotiSetting = function () {
            $scope._notification.NotificationSettings = $scope.NotificationSettingList;
            $scope._notification.OrganizationId = _OrgId;
            API.post('/OrgSettings/SaveNotifSettings', JSON.stringify($scope._notification)).then(function (data) {
            });

        };

    }]);

})(angular.module('AdminCoachModuleSPA'));