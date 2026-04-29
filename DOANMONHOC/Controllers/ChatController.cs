using System;
using System.Net.Http;
using System.Text;
using System.Threading.Tasks;
using System.Web.Mvc;
using Newtonsoft.Json; 

public class ChatController : Controller
{
   
    private static readonly string _apiKey = "AIzaSyApwml8POpZQahuMe1hVep8k7Q8g04JL50";
    
    private static readonly string _url = "https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-lite-latest:generateContent?key=" + _apiKey;

    [HttpPost]
    public async Task<JsonResult> GetResponse(string message)
    {
        try
        {
            using (var client = new HttpClient())
            {
              
                var requestBody = new
                {
                    contents = new[] {
                        new {
                            role = "user",
                            parts = new[] { new { text = message } }
                        }
                    }
                };

                var json = JsonConvert.SerializeObject(requestBody);
                var content = new StringContent(json, Encoding.UTF8, "application/json");

                var response = await client.PostAsync(_url, content);
                var responseString = await response.Content.ReadAsStringAsync();

                if (response.IsSuccessStatusCode)
                {
                    dynamic result = JsonConvert.DeserializeObject(responseString);
                 
                    string reply = result.candidates[0].content.parts[0].text;
                    return Json(new { success = true, reply = reply });
                }

                return Json(new { success = false, error = "Lỗi API: " + response.StatusCode + " - " + responseString });
            }
        }
        catch (Exception ex)
        {
            return Json(new { success = false, error = "Lỗi hệ thống: " + ex.Message });
        }
    }
}