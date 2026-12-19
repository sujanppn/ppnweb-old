(function (module) {
    module.controller('PPPUniformInformationCtrl', ['$scope', 'API', function ($scope, API) {

        var _orgId = 0;
        if (localStorage._OrgId > 0 && localStorage._OrgId != undefined) {
            _orgId = localStorage._OrgId;
        }

        var _sportsID = 0;
        $scope._sportsName = '';

        if (localStorage._UserType == 'Coach') {
            $scope.isCoach = true;
            if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
                _sportsID = parseInt(localStorage._OrgSportsId);
                $scope._sportsName = localStorage._OrgSportsName;
            }
        }
        else if (localStorage._UserType == 'Player') {
            if (localStorage._SelectedSportsId && localStorage._SelectedSportsId !== '0') {
                _sportsID = localStorage._SelectedSportsId;
                $scope._sportsName = localStorage._SelectedSportsName.toLowerCase();
            }
        }

        $scope._newSports = {};
        $scope._defaultSportName = "";

        $scope.currentPlayerJerseyNum = "";

        var getSportsType = function () {

            API.get("/SportsType").then(function (data) {

                var SportsId = (data.length > 0) ? data[0].Id : '';
                GetUniformLookUpList(SportsId);

            });

        };

        var GetUniformLookUpList = function () {
            API.get("/PlayerSettings/GetUnifromLookUp/" + _sportsID, false).then(function (data) {

                $scope.UniformList = data.Data;
                getUniformMesermentData();
            });
        };

        if (_sportsID) {
            GetUniformLookUpList();
        }

        $scope.SaveUniform = function () {
            var playerUserMesermentList = [];
            var model = {};
            angular.forEach($scope.UniformList, function (item) {
                model = {};
                model.UniformId = item.Id;
                model.SizeMeasurement = item.SizeMeasurement;
                model.UserUniformId = item.UserUniformId;
                playerUserMesermentList.push(model);
            });

            var sendToObj = {
                UserId: $scope.$parent.currentPlayerId,
                SportsId: localStorage._OrgSportsId,                
                modelsList: []
            };
            if ($scope.currentPlayerJerseyNum) {
                sendToObj.JerseyNumber = $scope.currentPlayerJerseyNum
            }
            sendToObj.modelsList = playerUserMesermentList;
            
            API.post("/PlayerSettings/SavePlayerUniformData", sendToObj, false).then(function (data) {

            });
        };

        var getUniformMesermentData = function () {
            $scope.requestedUserId = '';
            $scope.requestedUserId = $scope.$parent.currentPlayerId;

            var url = "/PlayerSettings/GetUserUniform/" + _sportsID + '/' + $scope.requestedUserId;
            
            API.get(url, false).then(function (data) {
                if (data.Message.length > 0) {
                    if (data.Message[0].Value !== null && data.Message[0].Value !== '') {
                        $scope.currentPlayerJerseyNum = parseInt(data.Message[0].Value);
                    }
                    else {
                        $scope.currentPlayerJerseyNum = null;
                    }
                }
                
                if ($scope.UniformList.length > 0 && data.Data != null && data.Data.length > 0 && data.Data != 'undefined') {
                    
                    for (var i = 0; i < $scope.UniformList.length; i++) {

                        for (var j = 0; j < data.Data.length; j++) {

                            if ($scope.UniformList[i].Id == data.Data[j].UniformId) {
                                $scope.UniformList[i].SizeMeasurement = data.Data[j].SizeMeasurement;
                                $scope.UniformList[i].UserUniformId = data.Data[j].UserUniformId;
                                break;
                            }
                        }

                    }
                }
            });
        };

        var sizeType = [
            { Id: 'S', Value: 'S' },
            { Id: 'M', Value: 'M' },
            { Id: 'L', Value: 'L' },
            { Id: 'XL', Value: 'XL' },
            { Id: 'XXL', Value: 'XXL' },
            { Id: 'XXXL', Value: 'XXXL' },
            { Id: 'Y-S', Value: 'Y-S' },
            { Id: 'Y-M', Value: 'Y-M' },
            { Id: 'Y-L', Value: 'Y-L' },
            { Id: 'Y-XL', Value: 'Y-XL' }
        ];

        $scope.sizeTypeList = sizeType;

        $scope.UniformInfoInit = function () {
            getSportsType();
        };

    }]);

})(angular.module('PlayerPublicProfileModule'));