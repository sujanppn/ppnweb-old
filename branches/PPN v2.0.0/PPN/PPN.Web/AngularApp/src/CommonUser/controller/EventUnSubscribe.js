
(function (module) {
    
    module.controller('EventUnSubscribeCtrl', ['$scope', 'API', 'dialogService', '$location', function ($scope, API, dialogService, $location) {

        //$('#btnSubscribe').hide();
        $scope.$watch(
        function ($scope) {
            var bool = false;
            if ($scope.EventUnSubscribeList != undefined) {
                for (var i = 0; i < $scope.EventUnSubscribeList.length; i++) {
                    if (!$scope.EventUnSubscribeList[i].IsUnSubscribed) {
                        bool = false;
                        //$('#btnSubscribe').hide();
                        break;
                    }
                    else {
                        bool = true;
                        //$('#btnSubscribe').show();
                    }
                }
            }
            return bool;
        },

       function (newValue) {
           //if (newValue) {$('#btnSubscribe').show();}
           //else { $('#btnSubscribe').hide();}
           $scope._checkedAll = newValue;
       });

        var GetEventUnSubscribeList = function () {
            API.get("/Scheduler/GetUnSubscribeEventList/" + global.userTimezoneOffset).then(function (data) {
                $scope.EventUnSubscribeList = data;
            });
        };
        GetEventUnSubscribeList();

        $scope.onAttendanceCheckAllHandle = function () {
            angular.forEach($scope.EventUnSubscribeList, function (obj, key) {
                obj.IsUnSubscribed = $scope._checkedAll;
                //if (obj.IsUnSubscribed) {
                //    $('#btnSubscribe').show();
                //}
            });
        }

        $scope.subScribeEvent = function () {

            $scope.subscribeEvent = {
                EventUnSubscribeModelList: [],
            };
            $scope.subscribeEvent.EventUnSubscribeModelList = [];
            angular.forEach($scope.EventUnSubscribeList, function (obj, key) {
                if (obj.IsUnSubscribed) {
                    $scope.subscribeEvent.EventUnSubscribeModelList.push({ EventUnSubscribeId: obj.EventUnSubscribeId })
                }
            });
            API.post("/Scheduler/SubscribeEvent", JSON.stringify($scope.subscribeEvent)).then(function (data) {
                GetEventUnSubscribeList();
            });


        };
    }]);

})(angular.module('CommonEventUnSubscribeModule', []));