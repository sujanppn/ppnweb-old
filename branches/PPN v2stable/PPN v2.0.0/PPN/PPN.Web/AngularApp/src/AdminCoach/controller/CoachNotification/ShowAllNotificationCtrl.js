

(function (module) {

    module.controller('ShowAllNotificationCtrl', ['$scope', 'API', '$window', function ($scope, API, $window) {

        $window.document.title = "Notification";

        $scope.msgHideShow = false;
        var userTimezone = new Date().getTimezoneOffset() * (-1);

        $scope.checkSelectCounter = [];

        $scope.paging = { Number: 1, Size: 20, LoadMoreEnabled: true };

        $scope.allCheckBox = false;
        //$('#showHideDelete').hide();
        $scope.selectAllChecked = function () {
            if ($scope.allCheckBox == false) {
                $scope.allChecked = true;
                //$('#showHideDelete').show();
                angular.forEach($scope.NotificationList, function (obj, key) {
                    $scope.NotificationList[key].check = true;
                });
            }
            else {
                $scope.allChecked = false;
                angular.forEach($scope.NotificationList, function (obj, key) {
                    $scope.NotificationList[key].check = false;
                });
                //$('#showHideDelete').hide();
            };

        };

        var GetNotificationList = function () {
            API.get('/Notification/GetUnreadNotifMessages/20/1', { ShowLoader: true }).then(function (data) {
                $scope.NotificationList = data;

                // to change coach and player label into teacher and student respectively
                setTimeout(function () {
                    global.changeCoachPlayerIntoTeacherStudent();
                    console.log(2323);
                }, 3000);

            });
        }
        GetNotificationList();


        var DetailsByShortNotification = function (ShortMessageId) {
            API.get('/Notification/MarkNotifAsRead?' + ShortMessageId).then(function (data) {
                $scope.DetailNotification = data;
                GetNotificationList();
            });
        }
        $scope.ReadDetailsNotification = function (NotificationId) {
            ShortMessageId = [];

            ShortMessageId.push(NotificationId);
            var myParam = "";
            for (var i = 0; i < ShortMessageId.length; i++) {
                myParam += "&nos=" + ShortMessageId[i];
            }
            myParam = myParam.substring(1, myParam.length);
            DetailsByShortNotification(myParam);

            try {
                var myEl = angular.element(document.querySelector('#black-barOrgBar'));
                var myScope = angular.element(myEl).scope();
                myScope.ReadDetailsNotification(NotificationId);
            } catch (ex) {

            }
        };

        $scope.deleteNotifiction = function () {

            var myParam = "";
            deleteMutipleNotification = [];

            angular.forEach($scope.NotificationList, function (obj, key) {

                if (obj.check === true) {
                    deleteMutipleNotification.push(obj.NotificationId);
                }

            });

            for (var i = 0; i < deleteMutipleNotification.length; i++) {

                myParam += "&nos=" + deleteMutipleNotification[i];
            }
            myParam = myParam.substring(1, myParam.length);

            if (confirm('Do you want to delete?')) {
                API.delete("/Notification/DeleteNotification?" + myParam, { ShowLoader: true }).then(function (data) {
                    $scope.allCheckBox = false;
                    GetNotificationList();

                    if ($scope.NotificationList.length > 50) {
                        $scope.msgHideShow = true;
                        $scope.DeleteMsg = "50 Notification is Deleted Successfully !";
                    } else {

                        $scope.msgHideShow = false;
                        $scope.DeleteMsg = "";
                    }


                });
            }

        };

        $scope.deleteAllNotification = function () {

            if (confirm('Do you want to delete?')) {
                API.delete("/Notification/DeleteAllNotification").then(function (data) {
                    GetNotificationList();
                });
            }

        };

        $scope.deleteSelectedNotification = function () {
            var deleteNotificationIds = [];
            angular.forEach($scope.NotificationList, function (obj, key) {
                if (obj.check === true) {
                    deleteNotificationIds.push(obj.NotificationId);
                }
            });

            if (deleteNotificationIds.length < 1) {
                alert('Please select atleast one notification');
                return;
            }

            if (confirm('Do you want to delete?')) {
                API.post("/Notification/DeleteSelectedNotification", deleteNotificationIds).then(function (data) {
                    $scope.allCheckBox = true;
                    $scope.selectAllChecked();
                    GetNotificationList();
                    $scope.allCheckBox = false;
                });
            }
        };

        $scope.ReadshortMessage = function () {


        };

        $scope.checkCounter = function (notiId, index) {
            var initVal = 0;
            if (notiId == 'selectAll') {

                if ($('#selectAll').is(":checked")) {

                    angular.forEach($scope.NotificationList, function (obj, key) {
                        initVal++;
                        if (initVal <= 49) {
                            $scope.NotificationList[key].check = true;
                            $scope.checkSelectCounter.push($scope.NotificationList[key].NotificationId);
                        }
                    });
                }
                else {
                    angular.forEach($scope.NotificationList, function (obj, key) {
                        $scope.NotificationList[key].check = false;
                    });
                    $scope.checkSelectCounter = [];
                    initVal = 0;
                }
            }
            else {
                if ($('#notification' + index).is(":checked")) {
                    $scope.checkSelectCounter.push(notiId);
                }
                else {
                    $scope.checkSelectCounter.splice($.inArray(notiId, $scope.checkSelectCounter), 1);
                }
            }
            //console.log($scope.checkSelectCounter);

        };

        $scope.loadMoreNotifications = function () {
            if (!$scope.paging.LoadMoreEnabled) {
                return;
            }
            $scope.paging.Number++;
            API.get('/Notification/GetUnreadNotifMessages/' + $scope.paging.Size + '/' + $scope.paging.Number, { ShowLoader: true }).then(function (data) {
                if (data.length) {
                    for (var i = 0; i < data.length; i++) {
                        $scope.NotificationList.push(data[i]);
                    }
                }
                else {
                    $scope.paging.LoadMoreEnabled = false;
                    $scope.paging.Number = 1;
                }
            });
        };

    }]);

})(angular.module('AdminCoachModuleSPA'));
