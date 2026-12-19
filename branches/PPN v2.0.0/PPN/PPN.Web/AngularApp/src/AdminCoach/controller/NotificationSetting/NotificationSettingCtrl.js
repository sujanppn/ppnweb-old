
(function (module) {

    module.controller('NotificationSettingCtrl', ['$scope', 'API', '$compile', '$window', '$location', '$timeout',
        function ($scope, API, $compile, $window, $location, $timeout) {

            window.document.title = "Notification Setting";
            var _orgId = 0;
            if (localStorage._OrgId && localStorage._OrgId !== '0') {
                _orgId = localStorage._OrgId;
            }
            $scope.notificationSettingVm = {};
            $scope._saveNotificationSetting = function () {
                var sendToObj = {
                    OrganizationId: _orgId,
                    ApplyToAllOrg: false,
                    ListNotificationSettingItemModel: []
                };
                //  angular.copy($scope.notificationSettingVm, sendToObj.ListNotificationSettingItemModel);
                //  angular.forEach($scope.notificationSettingVm, function (item, key) {
                //    var model = {}
                //    if (item.ModuleCode)
                //    {
                //        model.ModuleCode = item.ModuleCode;
                //        model.BlockPushNotification = item.BlockPushNotification;
                //        model.BlockEmail = item.BlockEmail;
                //        sendToObj.ListNotificationSettingItemModel.push(model);
                //    }
                //});

                var matchedItem = null;
                var model = {};

                angular.forEach($scope.notificationSettingVm, function (item, key) {
                    matchedItem = global.getMatchedPropertyByProperty(originalNotifSettingList, "ModuleCode", item.ModuleCode);
                    if (matchedItem) {
                        if (item.BlockPushNotification !== matchedItem.BlockPushNotification || item.BlockEmail !== matchedItem.BlockEmail) {
                            model = {};
                            model.ModuleCode = item.ModuleCode;
                            model.BlockPushNotification = item.BlockPushNotification;
                            model.BlockEmail = item.BlockEmail;
                            sendToObj.ListNotificationSettingItemModel.push(model);
                        }
                    }
                });

                API.post('/Settings/NotificationSettingUpdate', sendToObj).then(function (data) {
                    listOfSetting();
                });
            };

            var originalNotifSettingList = [];
            var listOfSetting = function () {
                API.get('/Settings/GetUserNotificationSettingList/' + _orgId, {ShowLoader:true}).then(function (data) {
                    $scope.notificationSettingVm = [];
                    originalNotifSettingList = [];                    
                    //var model;
                    //angular.forEach(data.Data, function (item, key) {
                    //    model = {}
                    //    if (item.ModuleCode) {
                    //        model.Title = item.Title;
                    //        model.ModuleCode = item.ModuleCode;
                    //        model.BlockPushNotification = item.BlockPushNotification;
                    //        model.BlockEmail = item.BlockEmail;
                    //        model.UseForMessage = item.UseForMessage;
                    //        model.UseForNotification = item.UseForNotification;
                    //        model.DisplayText = item.DisplayText;

                    //       // originalNotifSettingList.push(model);
                    //        $scope.notificationSettingVm.push(model);
                    //    }
                    //});

                    angular.copy(data.Data, $scope.notificationSettingVm);
                    angular.copy(data.Data, originalNotifSettingList);
                })
            };
            listOfSetting();

        }]);
    

})(angular.module('AdminCoachModuleSPA'));
