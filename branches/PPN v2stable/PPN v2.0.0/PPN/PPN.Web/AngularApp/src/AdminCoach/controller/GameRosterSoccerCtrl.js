
(function (module) {

    // SOCCER
    module.controller('GameRosterSoccerCtrl', ['$scope', 'API', '$compile', 'dialogService', '$location',
   function ($scope, API, $compile, dialogService, $location) {

       $scope.tooltipTrigger = 'hover';
       $scope.isMobNTab = false;
       var isMobNTab = window.global.isTabOrMobile;

       if (isMobNTab) {
           $scope.isMobNTab = true;
           $scope.tooltipTrigger = 'click';
       }

       var path = $location.search();
       var eventMetaID = path.eid;
       var _seasonTeamId = path.sid;
       var returnUrl = path.ReturnUrl;

       var _orgId = 0;

       if (localStorage._OrgId && localStorage._OrgId !== '0') {
           _orgId = parseInt(localStorage._OrgId);
       }
       else {
           location.assign(baseURL + '/admin-c#/organization?orgid=0');
       }

       var _sportsID = 0;
       if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
           _sportsID = parseInt(localStorage._OrgSportsId);
       }

       var printCount = 0;
       var isPrintPage = false;
       if (window.location.href.indexOf('gameRosterSoccerPrint') > -1) {
           isPrintPage = true;
       }

       /************************* Season Team Section *****************************/

       var dummyTeamLogoURL = baseURL + '/Content/images/dummy-profile-img.png';
       $scope.dummyUserPhoto = baseURL + '/Content/assets/images/ppn/user.jpg';
       $scope.editMode_SeasonTeam = false;
       $scope._rosterPositionList = [];
       $scope._rosterLookup = {};
       $scope._lineupCard = {};
       $scope._substituteCard = [];
       $scope._gameEvent = null;
       $scope._printLineupCard = [];
       $scope._printSubstituteCard = [];

       $scope._seasonTeam = {};
       $scope._coachListForPrint = [];

       $scope._roster = [];
       $scope._orderBy = {
           forAvailablePlayers: 'UserFullName',
           forRoster: 'UserFullName',
           listForAvailablePlayers: [{ Value: 'UserFullName', Label: 'Player Name' }, { Value: 'LastPosition', Label: 'Position' }, { Value: 'LastSeasonTeamName', Label: 'Team' }],
           listForRoster: [{ Value: 'UserFullName', Label: 'Player Name' }, { Value: 'PlayerPosition', Label: 'Position' }, { Value: 'SeasonTeam', Label: 'Team' }]
       };

       // Unique PlayerIds loaded initially in roster positions
       var tempPositions = ['GK', 'DF', 'MF', 'FW'];
       //["isTrusted", "item", "from", "clone", "oldIndex", "newIndex"]

       var lineupCount = 11;
       var substituteCount = 7;
       $scope.rosterSubmitButtonText = 'Submit';
       try {
           var roleList = JSON.parse(localStorage['_Roles'])['ROLELIST'];
           var currentOrg = global.getMatchedPropertyByProperty(roleList, 'OrganizationId', parseInt(localStorage['_OrgId']), null);
           if (currentOrg['RoleName'] === 'Org_Admin' || currentOrg['RoleName'] === 'Org_Executive') {
               $scope.rosterSubmitButtonText = 'Approve';
           }
       } catch (e) {
           console.log('Error regarding user roles.');
       }

       //Pre-defined roster position holders
       //$scope._rp = { GK: [], DF: [], MF: [], FW: [] };

       //Soccer changes
       $scope._startingXI = {};

       var initializeStartingXI = function () {
           $scope._startingXI = {
               P1: [],
               P2: [],
               P3: [],
               P4: [],
               P5: [],
               P6: [],
               P7: [],
               P8: [],
               P9: [],
               P10: [],
               P11: []
           };
       };
       initializeStartingXI();

       $scope._formationList = global.getSoccerFormations();

       function displayCoach(title) {
           return;
           var element = $('#' + title);
           $.get(baseURL + '/Components/Organization/PartialViews/' + title + '.html?d=' + (new Date()).getMilliseconds()).success(function (data) {
               element.html('');
               element.append(data);
               $compile(element.contents())($scope);
               $scope.$apply();
           });
       }

       //Get all data for this game event of season team
       var getGameRosterDetails = function () {
           API.get('/organization/GetGameRosterDetails/' + eventMetaID, { ShowLoader: true }).then(function (data) {
               //console.log('GetGameRosterDetails');
               //console.log(data);

               initializeLineupCards();
               initializeStartingXI();

               var currentFormationId = $scope._formationList[0].Id;

               var tempFormationId = '';
               if (data.OrgGameEvent.RosterFormation) {
                   tempFormationId = global.getMatchedPropertyByProperty($scope._formationList, 'Value', data.OrgGameEvent.RosterFormation, 'Id');
                   if (tempFormationId) {
                       currentFormationId = tempFormationId;
                   }
               }
               else if (data.OrgGameEvent.DefaultFormation) {
                   tempFormationId = global.getMatchedPropertyByProperty($scope._formationList, 'Value', data.OrgGameEvent.DefaultFormation, 'Id');
                   if (tempFormationId) {
                       currentFormationId = tempFormationId;
                   }
               }

               $scope.currentFormationId = currentFormationId;

               $scope.handleFormationChange(true);

               //$scope._seasonTeam = data.OrgSeasonTeam;

               $scope._availablePlayers = data.OrgPlayerConfigList;
              
               $scope._coachListForPrint = data["OrgCoachConfigList"];

               $scope._teamCoaches = data["OrgCoachConfigList"];

               if (data.OrgGameEvent.RosterPhoto != null && data.OrgGameEvent.RosterPhoto != '') {
                   $scope.teamLogo = data.OrgGameEvent.RosterPhoto + '?v=' + Date.now();
               }
               else {
                   $scope.teamLogo = dummyTeamLogoURL;
               }

               if (data["OrgGameEvent"]["GameRosterStatus"]) {
                   data["OrgGameEvent"].GameRosterStatus = data["OrgGameEvent"].GameRosterStatus.toLowerCase();
               }

               $scope._gameEvent = data["OrgGameEvent"];

               $scope._rosterPositionList = data["OrgSportWisePositionList"];
               if (data["OrgGameEvent"].GameRosterStatus == 'new') {
                   $scope._roster = [];
               }
               else {
                   $scope._roster = data["OrgGameRosterPlayerList"];
               }

               var tempPositionShortName = '';

               if (data["OrgGameEvent"].GameRosterStatus !== 'new') {
                   angular.forEach(data['LineUpCardList'], function (obj, key) {
                       tempPositionShortName = global.getMatchedPropertyByProperty($scope._rosterPositionList, 'PositionId', obj.PositionId, 'ShortName');
                       obj.ShortName = tempPositionShortName;
                       if (!obj.IsSubstitute) {
                           $scope._lineupCard['SL' + obj['LineUpNumber']].push(obj);
                           $scope._printLineupCard.push(obj);

                           try {
                               $scope._startingXI['P' + obj.PositionSerialNo].push(obj);
                           } catch (e) {
                               console.log(e);
                           }
                       }
                       else {
                           $scope._substituteCard.push(obj);
                       }
                   });
               }

               setTimeout(function () {
                   angular.forEach($scope._roster, function (obj, key) {
                       $('#player-' + obj.PlayerId).css("background-color", "#F2F2F2");
                   });
               }, 1500);

               if (isPrintPage) {
                   printCount++;
                   if (printCount < 2) {
                       setTimeout(function () {
                           window.print();
                       }, 3000);
                   }
               }
           });
       };
       
       var loadLookUpList = function (isInit) {
           API.get('/OrganizationLookup/GetOrgSeasonTeamLookUpJSON?orgId=' + _orgId + '&sportsId=' + _sportsID + '&lookupFor=PLAYINGCATEGORY,ORGSPONSER').then(function (data) {
                   $scope._rosterLookup = data;
                   if (isInit) {
                       getGameRosterDetails();
                   }
               });
       };
       loadLookUpList(true);

       /************************* Coach Section *****************************/

       $scope._orgCoaches = [];
       $scope._coaches = { HC: {}, AC: [], RC: {}, TM: {}, SP: {} };
       $scope._search = { HC: '', AC1: '', AC2: '', RC: '', TM: '', SP: '' };

       /*

       function setEmptyCoachTemplate(type) {
           var element = $('#' + type);
           var template = '<div ng-click="_getCoachList(' + "'" + type + "'" + ')"><div class="rost-img-wrapper"><img src="/Content/assets/images/adduser.png"> </div></div>';
           element.html('');
           element.append(template);
           $compile(element.contents())($scope);
       };

       $scope._getCoachList = function (type) {
           $scope._orgCoaches = [];
           if (_orgId === undefined || _orgId === '') {
               return;
           }
           else {
               if (type === 'HC' || type === 'RC' || type === 'AC0' || type === 'AC1' || type === 'TM') {
                   API.get('/Organization/GetGameRosterCoachList/' + _orgId + '/' + eventMetaID).then(function (data) {
                       $scope._orgCoaches = data['CoachInfo'];
                   //    $('#' + type + 'Modal').modal('show');
                       global.slideModalShow('#' + type + 'Model', '.page-header', 'S');
                   });
               }
           }
       };

       $scope._saveCoach = function (coach, type) {

           if (coach !== null) {
               var coachObj = {
                   GameRosterId: 0,
                   GameRosterCoachId: 0,
                   CoachId: 0,
                   CoachTitle: ''
               }

               if (type === 'HC' || type === 'RC' || type === 'TM') {

                   coachObj = {
                       GameRosterId: eventMetaID,
                       GameRosterCoachId: 0,
                       CoachId: coach.CoachId,
                       CoachTitle: type
                   }

                   API.post('/organization/SaveGameRosterCoach', JSON.stringify(coachObj)).then(function (data) {

                       angular.copy(coach, $scope._coaches[type]);
                       $scope._coaches[type].GameRosterCoachId = data.ReturnPrimaryID;

                       displayCoach(type);
                       //$('#' + type + 'Modal').modal('hide');
                       global.slideModalShow('#' + type + 'Model', '.page-header');
                       // $('#setAviableStatusSlider.popupSlide').attr('size', '');
                       $('#' + type + 'Model.popupSlide').attr('size', '');
                   });
               }
               else if (type === 'AC0' || type === 'AC1') {
                   coachObj = {
                       GameRosterId: eventMetaID,
                       GameRosterCoachId: 0,
                       CoachId: coach.CoachId,
                       CoachTitle: 'AC'
                   }

                   API.post('/organization/SaveGameRosterCoach', JSON.stringify(coachObj)).then(function (data) {

                       if (type.substr(type.length - 1) === '1' && $scope._coaches.AC[0] === undefined) {
                           $scope._coaches.AC.push(coach);
                           $scope._coaches.AC.push(coach);
                       }
                       else {
                           $scope._coaches.AC[type.substr(type.length - 1)] = coach;
                       }

                       $scope._coaches.AC[type.substr(type.length - 1)].GameRosterCoachId = data.ReturnPrimaryID;
                       displayCoach(type);
                       //$('#' + type + 'Modal').modal('hide');
                       global.slideModalShow('#' + type + 'Model', '.page-header');
                       // $('#setAviableStatusSlider.popupSlide').attr('size', '');
                       $('#' + type + 'Model.popupSlide').attr('size', '');
                   });
               }
           }
       };

       $scope._deleteCoach = function (type) {
           //return;
           if (confirm('Do you want to delete?')) {
               var deleteURL = '/organization/DeleteGameRosterCoach/';

               if (type === 'HC' || type === 'RC' || type === 'TM') {
                   deleteURL += $scope._coaches[type].GameRosterCoachId;
               }
               else if (type === 'AC0' || type === 'AC1') {
                   deleteURL += $scope._coaches.AC[type.substr(type.length - 1)].GameRosterCoachId;
               }

               API.delete(deleteURL).then(function (data) {
                   setEmptyCoachTemplate(type);
               });
           }
       };

       */

       // new changes - coach section
       $scope.seasonTeamRoles = [];
       var getSeasonTeamRoleList = function (isInit) {
           API.get('/OrganizationLookup/GetOrgSeasonTeamLookUpJSON?orgId=' + _orgId + '&sportsId=' + _sportsID + '&lookupFor=SEASONTEAMROLE').then(function (data) {
               if (data) {
                   $scope.seasonTeamRoles = data.SEASONTEAMROLE;
               }
           });
       };

       var initTeamCoach = function () {
           $scope._coach = {
               CoachId: "",
               CoachType: ""
           };
       }
       initTeamCoach();

       $scope._getCoachList = function (type) {
           $scope._orgCoaches = [];
           initTeamCoach();
           if (_orgId && _orgId !== '0') {
               API.get('/Organization/GetGameRosterCoachList/' + _orgId + '/' + eventMetaID).then(function (data) {
                   $scope._orgCoaches = data["CoachInfo"];
                   getSeasonTeamRoleList();
                   global.slideModalShow('#AddTeamCoachSlider', '.page-header', 'S');
               });
           }
       };

       $scope._saveCoach = function (coach) {

           if (coach !== null) {
               var coachObj = {
                   GameRosterId: eventMetaID,
                   GameRosterCoachId: 0,
                   CoachId: coach.CoachId,
                   CoachTitle: coach.CoachType
               }

               API.post('/organization/SaveGameRosterCoach', JSON.stringify(coachObj)).then(function (data) {
                   getGameRosterDetails();
                   global.slideModalShow('#AddTeamCoachSlider', '.page-header', 'S');
               });
           }
       };

       $scope._deleteCoach = function (coach) {
           if (confirm('Do you want to delete?')) {
               API.delete('/organization/DeleteGameRosterCoach/' + coach.GameRosterCoachId).then(function (data) {
                   getGameRosterDetails();
               });
           }
       };

       /*************************** Team Roster Section ********************************/

       $scope.orderByDataSourceForAvailablePlayers = {
           transport: {
               read: function (e) {
                   e.success($scope._orderBy["listForAvailablePlayers"]);
               }
           }
       };

       $scope.orderByDataSourceForRoster = {
           transport: {
               read: function (e) {
                   e.success($scope._orderBy["listForRoster"]);
               }
           }
       };

       function initializeLineupCards() {
           // Starting Lineup => SL
           $scope._lineupCard = {
               SL1: [],
               SL2: [],
               SL3: [],
               SL4: [],
               SL5: [],
               SL6: [],
               SL7: [],
               SL8: [],
               SL9: [],
               SL10: [],
               SL11: []
           };
           $scope._substituteCard = [];
       };

       function removeFromLineUpByPlayerId(playerId) {
           for (var i = 1; i <= lineupCount; i++) {
               if ($scope._lineupCard['SL' + i].length > 0 && $scope._lineupCard['SL' + i][0].PlayerId == playerId) {
                   $scope._lineupCard['SL' + i] = [];
                   $scope.$apply();
                   break;
               }
           }
       };

       function removeFromRoster(playerId) {
           for (var i = 0; i < $scope._roster.length; i++) {
               if ($scope._roster[i].PlayerId == playerId) {
                   $scope._roster.splice(i, 1);
                   break;
               }
           }
           $scope.$apply();
           $("#player-" + playerId).css("background-color", "#FFF");
       };

       function isDuplicateInRoster(playerId) {
           if (global.getMatchedPropertyByProperty($scope._roster, 'PlayerId', playerId, null) === null) {
               return false;
           }
           else {
               return true;
           }
       };

       function handleFilterPlayer(evt, sn) {
           try {
               //console.log('handleFilterPlayer');
               var playerId = parseInt($(evt.item).attr('playerid'));
               $('.tooltip').remove();

               $scope._startingXI['P' + sn].splice(evt.oldIndex, 1);

               $scope.$apply();

               //delete from lineup & roster
               removeFromRoster(playerId);
               removeFromLineUpByPlayerId(playerId);
               //deleteFromLineUp(playerId, pos);

           } catch (e) {
               console.log('Error removing player from roster position.');
               console.log(e);
           }
       };

       function setPositionPropertiesBySerialNo(sn) {
           var currentFormation = global.getMatchedPropertyByProperty($scope._formationList, 'Id', $scope.currentFormationId, null);
           //console.log(currentFormation);
           try {
               sn = parseInt(sn);
               $scope._startingXI['P' + sn][0]['PositionSerialNo'] = sn;
               var positionLookup = null;
               for (var i = 0; i < tempPositions.length; i++) {
                   if ($.inArray(sn, currentFormation[tempPositions[i]]) > -1) {
                       positionLookup = global.getMatchedPropertyByProperty($scope._rosterPositionList, 'ShortName', tempPositions[i], null);

                       $scope._startingXI['P' + sn][0]['PositionId'] = positionLookup['PositionId'];
                       $scope._startingXI['P' + sn][0]['PositionNumber'] = positionLookup['PositionNumber'];
                       $scope._startingXI['P' + sn][0]['PositionName'] = positionLookup['PositionName'];
                       $scope._startingXI['P' + sn][0]['ShortName'] = positionLookup['ShortName'];
                       break;
                   }
               }
               $scope.$apply();

           } catch (e) {
               console.log(e);
           }
       };

       function shiftPlayerInLineup(player, sn) {

           for (var i = 1; i <= lineupCount; i++) {
               if ($scope._lineupCard['SL' + i].length && $scope._lineupCard['SL' + i][0].PlayerId == player.PlayerId) {
                   $scope._lineupCard['SL' + i] = [];
                   break;
               }
           }
           $scope._lineupCard['SL' + sn].push(player);
           $scope.$apply();
       };

       // update position properties of startingXI & lineup card on formation change
       function updatePositionProperties(sn) {
           var currentFormation = global.getMatchedPropertyByProperty($scope._formationList, 'Id', $scope.currentFormationId, null);
           //console.log(currentFormation);
           try {
               sn = parseInt(sn);

               var positionLookup = null;
               for (var i = 0; i < tempPositions.length; i++) {
                   if ($.inArray(sn, currentFormation[tempPositions[i]]) > -1) {
                       positionLookup = global.getMatchedPropertyByProperty($scope._rosterPositionList, 'ShortName', tempPositions[i], null);

                       $scope._startingXI['P' + sn][0]['PositionId'] = positionLookup['PositionId'];
                       $scope._startingXI['P' + sn][0]['PositionNumber'] = positionLookup['PositionNumber'];
                       $scope._startingXI['P' + sn][0]['PositionName'] = positionLookup['PositionName'];
                       $scope._startingXI['P' + sn][0]['ShortName'] = positionLookup['ShortName'];

                       $scope._lineupCard['SL' + sn][0]['PositionId'] = positionLookup['PositionId'];
                       $scope._lineupCard['SL' + sn][0]['PositionNumber'] = positionLookup['PositionNumber'];
                       $scope._lineupCard['SL' + sn][0]['PositionName'] = positionLookup['PositionName'];
                       $scope._lineupCard['SL' + sn][0]['ShortName'] = positionLookup['ShortName'];

                       break;
                   }
               }

           } catch (e) {
               console.log(e);
           }
       };

       function updateAllPositionProperties() {
           for (var i = 1; i <= lineupCount; i++) {
               if ($scope._lineupCard['SL' + i].length) {
                   updatePositionProperties(i);
               }
           }
       }

       //Changes
       function handleAddPlayer(player, evt, sn) {
           //console.log('handleAddPlayerSoccer');

           var isDoopleGanger = checkDuplicate(sn, player.PlayerId);
           var isPositionOccupied = $scope._startingXI['P' + sn].length > 1;
           var tempPlayer = null, oldIndexStartingXI = -1, oldPlayerId = 0, oldPlayer;
           var oldSn = player['PositionSerialNo'] || 0; // Old serial no.

           try {
               setPositionPropertiesBySerialNo(sn);

               if (isDoopleGanger) { // Check duplicate in starting lineup
                   $scope._startingXI['P' + sn].splice(evt.newIndex, 1);
                   $scope.$apply();
                   alert('Cannot add duplicate player.');
               }
               else if (!evt.clone) {
                   // move from one position to another position or swap positions
                   if (isPositionOccupied) {

                       oldIndexStartingXI = evt.newIndex ? 0 : 1;
                       oldPlayer = $scope._startingXI['P' + sn][oldIndexStartingXI];

                       $scope._startingXI['P' + oldSn].push(oldPlayer);
                       setPositionPropertiesBySerialNo(oldSn);
                       $scope._lineupCard['SL' + oldSn] = [];
                       $scope._lineupCard['SL' + oldSn].push(oldPlayer);

                       $scope._startingXI['P' + sn].splice(oldIndexStartingXI, 1);
                       $scope._lineupCard['SL' + sn] = [];
                       $scope._lineupCard['SL' + sn].push(player);
                       $scope.$apply();
                   }
                   else {
                       shiftPlayerInLineup(player, sn);
                   }
               }
               else {

                   if (isPositionOccupied) {
                       // Remove old player from roster
                       oldIndexStartingXI = evt.newIndex ? 0 : 1;
                       oldPlayerId = $scope._startingXI['P' + sn][oldIndexStartingXI].PlayerId;
                       removeFromRoster(oldPlayerId);

                       // Replace startingXI position by a new player
                       tempPlayer = $scope._startingXI['P' + sn][evt.newIndex];
                       $scope._startingXI['P' + sn] = [];
                       $scope._startingXI['P' + sn].push(tempPlayer);

                       // Remove old player from lineup which was replaced
                       $scope._lineupCard['SL' + sn] = [];
                   }
                   $scope._roster.push(player);
                   $scope._lineupCard['SL' + sn].push(player);
                   $(evt.item).css("background-color", "#F2F2F2");
                   $scope.$apply();
               }
           } catch (e) {
               console.log(e);
           }

       };

       //Changes
       function checkDuplicate(sn, playerId) {
           var doopleGangerCount = 0;
           var hasDoopleGanger = false;
           for (var i = 1; i <= lineupCount; i++) {
               if ($scope._startingXI['P' + i].length && $scope._startingXI['P' + i][0].PlayerId == playerId) {
                   doopleGangerCount += 1;
                   if (doopleGangerCount > 1) {
                       hasDoopleGanger = true;
                       break;
                   }
               }
           }

           if (!hasDoopleGanger) {
               for (var i = 0; i < $scope._substituteCard.length; i++) {
                   if ($scope._substituteCard[i].PlayerId == playerId) {
                       hasDoopleGanger = true;
                       break;
                   }
               }
           }

           return hasDoopleGanger;
       };

       function checkDuplicateForSub(playerId) {
           var doopleGangerCount = 0;
           var hasDoopleGanger = false;
           for (var i = 1; i <= lineupCount; i++) {
               if ($scope._startingXI['P' + i].length && $scope._startingXI['P' + i][0].PlayerId == playerId) {
                   hasDoopleGanger = true;
                   break;
               }
           }

           if (!hasDoopleGanger) {
               for (var i = 0; i < $scope._substituteCard.length; i++) {
                   if ($scope._substituteCard[i].PlayerId == playerId) {
                       doopleGangerCount += 1;
                       if (doopleGangerCount > 1) {
                           hasDoopleGanger = true;
                           break;
                       }
                   }
               }
           }
           return hasDoopleGanger;
       }

       function handleAddSubstituteCard(evt, config) {

           var player = config["Player"];
           var isDuplicate = checkDuplicateForSub(player.PlayerId);

           if (isDuplicate) {
               $scope._substituteCard.splice(evt.newIndex, 1);
               $scope.$apply();
           }
           else {
               $scope._roster.push(player);
               $(evt.item).css("background-color", "#F2F2F2");
               $scope.$apply();
           }

       }

       function handleFilterSubstituteCard(evt) {
           try {
               //console.log('handleFilterSubstituteCard');
               var playerId = parseInt($(evt.item).attr('playerid'));
               $('.tooltip').remove();

               $scope._substituteCard.splice(evt.oldIndex, 1);
               $scope.$apply();

               //delete from roster
               removeFromRoster(playerId);

           } catch (e) {
               console.log('Error removing player from sub.');
               console.log(e);
           }
       }

       function configureSortableList() {

           //Available players list configurations
           $scope._availablePlayerConfig = {
               group: { name: 'available', pull: 'clone', put: false },
               animation: 150,
               sort: false
           };

           //RosterList configurations
           $scope._rosterConfig = {
               group: { name: 'roster', pull: false, put: false },
               animation: 150,
               sort: false
           };

           //Roster position configurations
           $scope._rosterPositionConfig = function (sn) {
               var configuration =
               {
                   group: { name: 'pos', pull: true, put: ['pos', 'available'] },
                   animation: 150,
                   filter: '.js-remove',
                   onFilter: function (evt) {
                       handleFilterPlayer(evt, sn);
                   },
                   onAdd: function (player, evt) {
                       handleAddPlayer(player, evt, sn);
                   },
                   sort: true,
                   onStart: function (e) {
                       $('.tooltip').hide();
                   }
               }
               return configuration;
           };

           //lineup configurations
           $scope._lineupConfig = function (lineupNumber) {
               var configuration =
               {
                   group: { name: 'startingLineup', pull: false, put: false },
                   animation: 150,
                   sort: false
               };
               return configuration;
           };

           //Substitute configurations
           $scope._substituteConfig = function () {
               var configuration =
               {
                   group: { name: 'substitute', pull: true, put: ['available', 'substitute'] },
                   animation: 150,
                   sort: true,
                   filter: '.js-remove',
                   onFilter: function (evt) {
                       handleFilterSubstituteCard(evt);
                   },
                   onAdd: function (item, evt) {
                       var config = {
                           Player: item
                       }
                       handleAddSubstituteCard(evt, config);
                   }
               };
               return configuration;
           }
       }

       // Default configs
       configureSortableList();

       //Save Roster section (roster position, lineups)
       $scope._saveRoster = function (type) {

           if (type !== 'SAVE' && type !== 'SUBMIT') {
               return;
           }

           var updateRoster = function (notify) {

               var tempFormation = global.getMatchedPropertyByProperty($scope._formationList, 'Id', $scope.currentFormationId, 'Value');
               if (!tempFormation) {
                   tempFormation = $scope._formationList[0].Value;
               }

               var saveObj = {
                   GameRosterId: eventMetaID,
                   SeasonTeamId: _seasonTeamId,
                   GameRosterName: $scope._gameEvent.EventTitle,
                   RosterStatusType: type,
                   Notify: notify,
                   RosterPositions: [],
                   LineUpCards: [],
                   RosterFormation: tempFormation
               };

               for (var i = 1; i <= lineupCount; i++) {
                   if ($scope._startingXI['P' + i].length) {
                       saveObj.RosterPositions.push(
                           {
                               PlayerId: $scope._startingXI['P' + i][0].PlayerId,
                               PositionId: $scope._startingXI['P' + i][0].PositionId || 1,//global.getMatchedPropertyByProperty($scope._rosterPositionList, 'ShortName', $scope._startingXI['P' + i][0].ShortName, 'PositionId'),
                               PriorityId: 0,
                               PositionSerialNo: $scope._startingXI['P' + i][0].PositionSerialNo || 0
                           }
                       );
                   }
               }

               var lineupPlayer;
               for (var i = 1; i <= lineupCount; i++) {
                   if ($scope._lineupCard['SL' + i].length) {
                       lineupPlayer = $scope._lineupCard['SL' + i][0];

                       saveObj.LineUpCards.push(
                           {
                               PlayerId: lineupPlayer.PlayerId,
                               LineUpNumber: i,
                               IsDesignatedHitter: false,
                               DesignatedHitterId: 0,
                               IsSubstitute: false,
                               PositionId: lineupPlayer.PositionId || 1,
                               PositionSerialNo: lineupPlayer.PositionSerialNo || 0
                           }
                       );
                   }
               }

               angular.forEach($scope._substituteCard, function (obj, key) {
                   saveObj.LineUpCards.push(
                       {
                           PlayerId: obj.PlayerId,
                           LineUpNumber: key + 1,
                           IsDesignatedHitter: false,
                           DesignatedHitterId: 0,
                           IsSubstitute: true,
                           PositionId: obj.PositionId ? obj.PositionId : $scope._rosterPositionList[2].PositionId,
                           PositionSerialNo: lineupCount + key + 1
                       }
                   );

                   saveObj.RosterPositions.push(
                        {
                            PlayerId: obj.PlayerId,
                            PositionId: obj.PositionId ? obj.PositionId : $scope._rosterPositionList[2].PositionId,
                            PriorityId: 0,
                            PositionSerialNo: lineupCount + key + 1
                        }
                    );
               });

               var rosterSize = $scope._roster.length;
               var maxSize = $scope._gameEvent.MaxRosterSize;
               var minSize = $scope._gameEvent.MinRosterSize;

               //console.log(saveObj);
               //return;
               if (rosterSize >= minSize && rosterSize <= maxSize) {
                   API.post('/organization/SaveGameRoster', JSON.stringify(saveObj)).then(function (data) {

                      
                       if (returnUrl && type === "SUBMIT") {
                           try {
                               localStorage._grEventMetaId = eventMetaID;
                               $location.url(returnUrl);
                           } catch (e) {
                               getGameRosterDetails();
                           }
                       }
                       else {
                           getGameRosterDetails();
                       }
                   });
               }
               else {
                   if (confirm("Roster size does not lie between " + minSize + "(min size) & " + maxSize + "(max size). Are you sure you want to save?")) {
                       API.post('/organization/SaveGameRoster', JSON.stringify(saveObj)).then(function (data) {

                           if (returnUrl && type === "SUBMIT") {
                               try {

                                   localStorage._grEventMetaId = eventMetaID;
                                   $location.url(returnUrl);
                               } catch (e) {
                                   getGameRosterDetails();
                               }
                           }
                           else {
                               getGameRosterDetails();
                           }
                       });
                   }
               }
           }

           //updateRoster(true);

           dialogService
           .showDialog('Notification confirmation', 'Do you want to notify the assigned members about this team roster?')
           .then(function () { updateRoster(true); }, function () { updateRoster(false); });
       };

       // Tooltip templates
       $scope._tooltip = function (player) {

           if (!player['PlayerPosition'] || player['PlayerPosition'].length === 0) {
               player['PlayerPosition'] = 'N/A';
           }
           if (!player['PlayerHitterType'] || player['PlayerHitterType'].length === 0) {
               player['PlayerHitterType'] = 'N/A';
           }
           var defaultDominantType = 'R';
           var dominantHtml = '';
           if (player['DominantJSON'] && player['DominantJSON'].length > 0) {
               angular.forEach(player['DominantJSON'], function (obj, key) {
                   if (!obj['DominantType']) {
                       obj['DominantType'] = defaultDominantType;
                   }
                   dominantHtml += '<span class="tip-span">' + obj['DominantPlaceName'] + ': ' + obj['DominantType'] + '</span>';
               });
           }
           if (!player['GraduationYear'] || player['GraduationYear'].length === 0) {
               player['GraduationYear'] = 'N/A';
           }

           var img = (player["UserProfileImage"]) ? player["UserProfileImage"] : (baseURL + '/Content/assets/images/ppn/user.jpg');

           var template = '<div class="tooltip-wrap clearfix"><div class="pull-left toltip-tauko"><img class="img-thumbnail" src="' + img +
               '" alt="" /></div><div class="pull-left toltip-jiu"><span class="tip-span"><b>' + player['UserFullName'] +
               '</b></span><span class="tip-span">Positions: ' + player['PlayerPosition'] + '</span>' + dominantHtml +
               '<span class="tip-span"> Graduation: ' + player['GraduationYear'] + '</span></div></div>';

           return {
               title: template,
               checked: true
           };
       };

       $scope._tooltipA = function (player) {
           //console.log(player);
           if (player['PlayerPosition'] === undefined || player['PlayerPosition'] === null || player['PlayerPosition'].length === 0) {
               player['PlayerPosition'] = 'N/A';
           }
           if (player['PlayerHitterType'] === undefined || player['PlayerHitterType'] === null || player['PlayerHitterType'].length === 0) {
               player['PlayerHitterType'] = 'N/A';
           }
           var defaultDominantType = 'R';
           var dominantHtml = '';
           if (player['DominantJSON'] && player['DominantJSON'].length > 0) {
               angular.forEach(player['DominantJSON'], function (obj, key) {
                   if (!obj['DominantType']) {
                       obj['DominantType'] = defaultDominantType;
                   }
                   dominantHtml += '<br>' + obj['DominantPlaceName'] + ': ' + obj['DominantType'];
               });
           }

           if (player['GraduationYear'] === undefined || player['GraduationYear'] === null || player['GraduationYear'].length === 0) {
               player['GraduationYear'] = 'N/A';
           }
           if (player['PlayerAge'] === undefined) {
               player['PlayerAge'] = 'N/A';
           }

           return {
               title: 'Positions: ' + player['PlayerPosition'] + dominantHtml + '<br/>Graduation: ' + player['GraduationYear'] +
                   '<br/>Age: ' + player['PlayerAge'] + ' yrs',
               checked: true
           };
       };

       $scope._tooltipR = function (player) {
           if (player['PlayerPosition'] === undefined || player['PlayerPosition'] === null || player['PlayerPosition'].length === 0) {
               player['PlayerPosition'] = 'N/A';
           }
           if (player['PlayerHitterType'] === undefined || player['PlayerHitterType'] === null || player['PlayerHitterType'].length === 0) {
               player['PlayerHitterType'] = 'N/A';
           }
           var defaultDominantType = 'R';
           var dominantHtml = '';
           if (player['DominantJSON'] && player['DominantJSON'].length > 0) {
               angular.forEach(player['DominantJSON'], function (obj, key) {
                   if (!obj['DominantType']) {
                       obj['DominantType'] = defaultDominantType;
                   }
                   dominantHtml += '<br>' + obj['DominantPlaceName'] + ': ' + obj['DominantType'];
               });
           }

           if (player['GraduationYear'] === undefined || player['GraduationYear'] === null || player['GraduationYear'].length === 0) {
               player['GraduationYear'] = 'N/A';
           }

           return {
               title: 'Positions: ' + player['PlayerPosition'] + dominantHtml + '<br/>Graduation: ' + player['GraduationYear'],
               checked: true
           };
       };

       $scope.tooltipContentA = function (player) {
           return $scope._tooltipA(player).title;
       }

       $scope.tooltipContent = function (player) {
           return $scope._tooltip(player).title;
       };

       var printObject = {
           SeasonTeamId: 0,
           EventMetaId: 0
       };
       $scope.printOptions = function () {
           $('#printOptionsModal').modal('show');
       };

       $scope._printGameRoster = function (optionName) {
           if (!eventMetaID || !_seasonTeamId) {
               alert('Invalid game event');
           }

           if (eventMetaID && _seasonTeamId) {
               var rosterPrintUrl = optionName === 'gameRosterPrintLineup' ? 'gameRosterSoccerPrintLineup' : 'gameRosterSoccerPrintForCoach';
               window.open(baseURL + '/admin-c#/' + rosterPrintUrl + '?eid=' + eventMetaID + '&sid=' + _seasonTeamId, '_blank');
           }
       };

       //Formation shuffle        
       var formation = [
          {
              "fname": 'srf1',
              "pos1": [{ "left": "2%", "bottom": "39.6%" }],
              "pos2": [{ "left": "15%", "bottom": " 2%" }],
              "pos3": [{ "left": "11%", "bottom": "25.6%" }],
              "pos4": [{ "left": "11%", "bottom": "52.6%" }],
              "pos5": [{ "left": "15%", "bottom": "76%" }],
              "pos6": [{ "left": "35%", "bottom": "2%" }],
              "pos7": [{ "left": "30%", "bottom": "25.6%" }],
              "pos8": [{ "left": "30%", "bottom": "52.6%" }],
              "pos9": [{ "left": "35%", "bottom": "76%" }],
              "pos10": [{ "left": "50%", "bottom": "25.6%" }],
              "pos11": [{ "left": "50%", "bottom": "52.6%" }]
          },
          {
              "fname": 'srf2',
              "pos1": [{ "left": "2%", "bottom": "39.6%" }],
              "pos2": [{ "left": "15%", "bottom": " 2%" }],
              "pos3": [{ "left": "11%", "bottom": "25.6%" }],
              "pos4": [{ "left": "11%", "bottom": "52.6%" }],
              "pos5": [{ "left": "15%", "bottom": "76%" }],
              "pos6": [{ "left": "25%", "bottom": "25.6%" }],
              "pos7": [{ "left": "25%", "bottom": "52.6%" }],
              "pos8": [{ "left": "34%", "bottom": "2%" }],
              "pos9": [{ "left": "38%", "bottom": "39.6%" }],
              "pos10": [{ "left": "34%", "bottom": "76%" }],
              "pos11": [{ "left": "52%", "bottom": "39.6%" }]
          },
          {
              "fname": 'srf3',
              "pos1": [{ "left": "2%", "bottom": "39.6%" }],
              "pos2": [{ "left": "15%", "bottom": " 2%" }],
              "pos3": [{ "left": "11%", "bottom": "25.6%" }],
              "pos4": [{ "left": "11%", "bottom": "52.6%" }],
              "pos5": [{ "left": "15%", "bottom": "76%" }],
              "pos6": [{ "left": "21%", "bottom": "39.6%" }],
              "pos7": [{ "left": "32%", "bottom": "18.6%" }],
              "pos8": [{ "left": "32%", "bottom": "59.6%" }],
              "pos9": [{ "left": "45%", "bottom": "2%" }],
              "pos10": [{ "left": "45%", "bottom": "76%" }],
              "pos11": [{ "left": "52%", "bottom": "39.6%" }]
          }
          ,
          {
              "fname": 'srf4',
              "pos1": [{ "left": "2%", "bottom": "39.6%" }],
              "pos2": [{ "left": "10%", "bottom": "15%" }],
              "pos3": [{ "left": "10%", "bottom": "63.6%" }],
              "pos4": [{ "left": "15%", "bottom": "39.6%" }],
              "pos5": [{ "left": "35%", "bottom": "2%" }],
              "pos6": [{ "left": "30%", "bottom": "25.6%" }],
              "pos7": [{ "left": "30%", "bottom": "52.6%" }],
              "pos8": [{ "left": "35%", "bottom": "76%" }],
              "pos9": [{ "left": "48%", "bottom": "15%" }],
              "pos10": [{ "left": "48%", "bottom": "63.6%" }],
              "pos11": [{ "left": "52%", "bottom": "39.6%" }]
          },
          {
              "fname": 'srf5',
              "pos1": [{ "left": "2%", "bottom": "39.6%" }],
              "pos2": [{ "left": "15%", "bottom": " 2%" }],
              "pos3": [{ "left": "11%", "bottom": "25.6%" }],
              "pos4": [{ "left": "11%", "bottom": "52.6%" }],
              "pos5": [{ "left": "15%", "bottom": "76%" }],
              "pos6": [{ "left": "25%", "bottom": "25.6%" }],
              "pos7": [{ "left": "25%", "bottom": "52.6%" }],
              "pos8": [{ "left": "45%", "bottom": "6%" }],
              "pos9": [{ "left": "40%", "bottom": "39.6%" }],
              "pos10": [{ "left": "45%", "bottom": "71.6%" }],
              "pos11": [{ "left": "55%", "bottom": "39.6%" }]
          },
          {
              "fname": 'srf6',
              "pos1": [{ "left": "2%", "bottom": "39.6%" }],
              "pos2": [{ "left": "10%", "bottom": "15%" }],
              "pos3": [{ "left": "10%", "bottom": "63.6%" }],
              "pos4": [{ "left": "15%", "bottom": "39.6%" }],
              "pos5": [{ "left": "25%", "bottom": "25.6%" }],
              "pos6": [{ "left": "25%", "bottom": "52.6%" }],
              "pos7": [{ "left": "34%", "bottom": "2%" }],
              "pos8": [{ "left": "38%", "bottom": "39.6%" }],
              "pos9": [{ "left": "34%", "bottom": "76%" }],
              "pos10": [{ "left": "50%", "bottom": "25.6%" }],
              "pos11": [{ "left": "50%", "bottom": "52.6%" }]
          },
          {
              "fname": 'srf7',
              "pos1": [{ "left": "2%", "bottom": "39.6%" }],
              "pos2": [{ "left": "20%", "bottom": " 2%" }],
              "pos3": [{ "left": "15%", "bottom": "20.6%" }],
              "pos4": [{ "left": "13%", "bottom": "39.6%" }],
              "pos5": [{ "left": "15%", "bottom": "58.6%" }],
              "pos6": [{ "left": "20%", "bottom": "76%" }],
              "pos7": [{ "left": "38%", "bottom": "6%" }],
              "pos8": [{ "left": "30%", "bottom": "51.6%" }],
              "pos9": [{ "left": "30%", "bottom": "27.6%" }],
              "pos10": [{ "left": "38%", "bottom": "74%" }],
              "pos11": [{ "left": "50%", "bottom": "39.6%" }]
          }];

       function srfGenerator(triggeredPillval) {

           var triggeredPill = triggeredPillval; //triggeredPillval='srf1'

           var selectedFormation = $.grep(formation, function (value, i) {
               return value.fname == triggeredPill;
           });
           var srfIndex = 1;

           $.each(selectedFormation[0], function (k, v) {
               var curPos = "pos" + srfIndex;

               if (k === curPos) {
                   $.each(v[0], function (k1, v1) {
                       var tgtSrfWrapper = '.srfTabs > .srfDiv:nth-child(' + srfIndex + ')';
                       $(tgtSrfWrapper).css(k1, v1);
                   });
                   srfIndex = srfIndex + 1;
               }
           });

       };

       $scope.handleFormationChange = function (isFirstLoad) {

           $('.srfTabs>.srfDiv:nth-child(n)').css({ 'top': 'initial', 'bottom': 'initial', 'left': 'initial', 'right': 'initial' });
           srfGenerator($scope.currentFormationId);

           try {
               var currentFormation = global.getMatchedPropertyByProperty($scope._formationList, 'Id', $scope.currentFormationId, null);

               $('ul#soccer-lineup .pos-title').remove();

               var midHtml = '<li class="clearfix me-li pos-title">Midfielders</li>';
               var forwardHtml = '<li class="clearfix me-li pos-title">Forwards</li>';

               var elem = $('ul#soccer-lineup li.st-lineup');

               $(midHtml).insertAfter($(elem[currentFormation['DF'].length]));
               $(forwardHtml).insertAfter($(elem[currentFormation['DF'].length + currentFormation['MF'].length]));

               if (!isFirstLoad) {
                   updateAllPositionProperties();
               }

           } catch (e) {
               console.log(e);
           }

       };
       if ($scope.isMobNTab) {
           $('.sub-ply-list-wrapper').css({ 'padding-right': '15px' });
       }
       var subPlyExpState = true;
       $(document).on('click', '.sub-ply-exp', function () {
           $('.sub-ply-exp i').toggleClass('fa-expand fa-compress');
           if (subPlyExpState) {
               var srfTabsHeight = $('.srfTabs').height();
               var newHeight = $('.sub-ply-list').height() + 70;
               if (newHeight < srfTabsHeight) {
                   $('.sub-ply-wrapper').height(newHeight);
               } else {
                   $('.sub-ply-wrapper').height(srfTabsHeight);
               }
               $('.sub-ply-wrapper').width('92.2%');
               $('.sub-ply-list-wrapper').css({ 'max-height': '90%' });
               subPlyExpState = false;
           }
           else {


               $('.sub-ply-list-wrapper').css({ 'max-height': '64%' });
               $('.sub-ply-wrapper').css({ 'height': '200px' });

               $('.sub-ply-wrapper').width('27%');
               subPlyExpState = true;
           }


       });

       $scope.AC0ModelCloseBtn = function () {
           global.slideModalShow('#AC0Model', '.page-header','S');
           $('#AC0Model.popupSlide').attr('size', '');
       };

       $scope.AC0ModelCompExp = function () {
           global.slideModalMinMax('#AC0Model', '.page-header','S');
       };

       $scope.HCModelCloseBtn = function () {
           global.slideModalShow('#HCModel', '.page-header','S');
           $('#HCModel.popupSlide').attr('size', '');
       };

       $scope.HCModelCompExp = function () {
           global.slideModalMinMax('#HCModel', '.page-header','S');
       };

       $scope.AC1ModelCloseBtn = function () {
           global.slideModalShow('#AC1Model', '.page-header','S');
           $('#AC0Model.popupSlide').attr('size', '');
       };

       $scope.AC1ModelCompExp = function () {
           global.slideModalMinMax('#AC1Model', '.page-header','S');
       };

       $scope.RCModelCloseBtn = function () {
           global.slideModalShow('#RCModel', '.page-header','S');
           $('#RCModel.popupSlide').attr('size', '');
       };

       $scope.RCModelCompExp = function () {
           global.slideModalMinMax('#RCModel', '.page-header','S');
       };

       $scope.TMModelCloseBtn = function () {
           global.slideModalShow('#TMModel', '.page-header','S');
           $('#TMModel.popupSlide').attr('size', '');
       };

       $scope.TMModelCompExp = function () {
           global.slideModalMinMax('#TMModel', '.page-header','S');
       };

   }]);

})(angular.module('AdminCoachModuleSPA'));